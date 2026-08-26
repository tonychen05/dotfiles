#!/usr/bin/env python3
"""Short-lived BlueZ pairing agent controlled with newline-delimited JSON."""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from typing import Any, Callable

import dbus
import dbus.mainloop.glib
import dbus.service
from gi.repository import GLib


BLUEZ = "org.bluez"
AGENT_IFACE = "org.bluez.Agent1"
AGENT_MANAGER_IFACE = "org.bluez.AgentManager1"
PROPERTIES_IFACE = "org.freedesktop.DBus.Properties"
DEVICE_IFACE = "org.bluez.Device1"
AGENT_PATH = "/org/quickshell/BluetoothAgent"


class Rejected(dbus.DBusException):
    _dbus_error_name = "org.bluez.Error.Rejected"


class Canceled(dbus.DBusException):
    _dbus_error_name = "org.bluez.Error.Canceled"


def emit(event: dict[str, Any]) -> None:
    print(json.dumps(event, separators=(",", ":")), flush=True)


@dataclass
class PendingPrompt:
    kind: str
    accept: Callable[..., None]
    reject: Callable[[Exception], None]


class PromptBroker:
    """Own one outstanding asynchronous Agent1 response."""

    def __init__(self, output: Callable[[dict[str, Any]], None] = emit) -> None:
        self.output = output
        self.pending: PendingPrompt | None = None

    def request(
        self,
        kind: str,
        accept: Callable[..., None],
        reject: Callable[[Exception], None],
        **fields: Any,
    ) -> None:
        self.cancel("A newer authentication request replaced this one")
        self.pending = PendingPrompt(kind, accept, reject)
        self.output({"type": "prompt", "kind": kind, **fields})

    def cancel(self, reason: str = "Authentication was cancelled") -> None:
        pending, self.pending = self.pending, None
        if pending is not None:
            pending.reject(Canceled(reason))

    def respond(self, message: dict[str, Any]) -> None:
        if self.pending is None:
            raise ValueError("No authentication prompt is active")

        pending = self.pending
        response_type = message.get("type")
        if response_type == "reject":
            self.pending = None
            pending.reject(Rejected("Authentication rejected by user"))
        elif pending.kind == "pin" and response_type == "pin":
            pin = str(message.get("pin", ""))
            if not pin:
                raise ValueError("PIN cannot be empty")
            self.pending = None
            pending.accept(dbus.String(pin))
        elif pending.kind == "passkey" and response_type == "passkey":
            raw = str(message.get("passkey", ""))
            if not raw.isdigit() or len(raw) > 6:
                raise ValueError("Passkey must contain at most six digits")
            value = int(raw)
            if value > 999999:
                raise ValueError("Passkey must be between 0 and 999999")
            self.pending = None
            pending.accept(dbus.UInt32(value))
        elif pending.kind in {"confirmation", "authorization"} and response_type == "accept":
            self.pending = None
            pending.accept()
        else:
            raise ValueError(f"Response {response_type!r} does not match {pending.kind!r}")


class BluetoothAgent(dbus.service.Object):
    def __init__(self, bus: dbus.SystemBus, selected_address: str) -> None:
        super().__init__(bus, AGENT_PATH)
        self.bus = bus
        self.selected_address = selected_address.upper()
        self.prompts = PromptBroker()

    def _device_address(self, device_path: dbus.ObjectPath) -> str:
        device = self.bus.get_object(BLUEZ, device_path)
        props = dbus.Interface(device, PROPERTIES_IFACE)
        return str(props.Get(DEVICE_IFACE, "Address")).upper()

    def _check_device(self, device_path: dbus.ObjectPath) -> None:
        if self._device_address(device_path) != self.selected_address:
            raise Rejected("Authentication request is for a different device")

    @dbus.service.method(AGENT_IFACE, in_signature="", out_signature="")
    def Release(self) -> None:
        self.prompts.cancel("Bluetooth released the authentication agent")
        emit({"type": "cancelled", "reason": "released"})

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="s",
        async_callbacks=("accept", "reject"),
    )
    def RequestPinCode(self, device, accept, reject) -> None:
        try:
            self._check_device(device)
        except Exception as error:
            reject(error)
            return
        self.prompts.request("pin", accept, reject)

    @dbus.service.method(AGENT_IFACE, in_signature="os", out_signature="")
    def DisplayPinCode(self, device, pin) -> None:
        self._check_device(device)
        emit({"type": "prompt", "kind": "displayPin", "code": str(pin)})

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="u",
        async_callbacks=("accept", "reject"),
    )
    def RequestPasskey(self, device, accept, reject) -> None:
        try:
            self._check_device(device)
        except Exception as error:
            reject(error)
            return
        self.prompts.request("passkey", accept, reject)

    @dbus.service.method(AGENT_IFACE, in_signature="ouq", out_signature="")
    def DisplayPasskey(self, device, passkey, entered) -> None:
        self._check_device(device)
        emit(
            {
                "type": "prompt",
                "kind": "displayPasskey",
                "code": f"{int(passkey):06d}",
                "entered": int(entered),
            }
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="ou",
        out_signature="",
        async_callbacks=("accept", "reject"),
    )
    def RequestConfirmation(self, device, passkey, accept, reject) -> None:
        try:
            self._check_device(device)
        except Exception as error:
            reject(error)
            return
        self.prompts.request(
            "confirmation", accept, reject, code=f"{int(passkey):06d}"
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="",
        async_callbacks=("accept", "reject"),
    )
    def RequestAuthorization(self, device, accept, reject) -> None:
        try:
            self._check_device(device)
        except Exception as error:
            reject(error)
            return
        self.prompts.request("authorization", accept, reject)

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="os",
        out_signature="",
        async_callbacks=("accept", "reject"),
    )
    def AuthorizeService(self, device, uuid, accept, reject) -> None:
        try:
            self._check_device(device)
        except Exception as error:
            reject(error)
            return
        self.prompts.request("authorization", accept, reject, service=str(uuid))

    @dbus.service.method(AGENT_IFACE, in_signature="", out_signature="")
    def Cancel(self) -> None:
        self.prompts.cancel()
        emit({"type": "cancelled", "reason": "bluez"})


class AgentApplication:
    def __init__(self, address: str) -> None:
        dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
        self.loop = GLib.MainLoop()
        self.bus = dbus.SystemBus()
        self.agent = BluetoothAgent(self.bus, address)
        manager_object = self.bus.get_object(BLUEZ, "/org/bluez")
        self.manager = dbus.Interface(manager_object, AGENT_MANAGER_IFACE)
        self.registered = False

    def register(self) -> None:
        self.manager.RegisterAgent(AGENT_PATH, "KeyboardDisplay")
        self.registered = True
        self.manager.RequestDefaultAgent(AGENT_PATH)
        GLib.io_add_watch(
            sys.stdin,
            GLib.IO_IN | GLib.IO_HUP | GLib.IO_ERR,
            self._on_stdin,
        )
        emit({"type": "ready"})

    def _on_stdin(self, stream, condition) -> bool:
        if condition & (GLib.IO_HUP | GLib.IO_ERR):
            self.stop()
            return False

        line = stream.readline()
        if not line:
            self.stop()
            return False
        try:
            message = json.loads(line)
            if message.get("type") == "stop":
                self.stop()
                return False
            self.agent.prompts.respond(message)
        except (ValueError, TypeError, json.JSONDecodeError) as error:
            emit({"type": "error", "message": str(error)})
        return True

    def stop(self) -> None:
        self.agent.prompts.cancel()
        if self.registered:
            try:
                self.manager.UnregisterAgent(AGENT_PATH)
            except dbus.DBusException:
                pass
            self.registered = False
        self.loop.quit()

    def run(self) -> None:
        self.register()
        try:
            self.loop.run()
        finally:
            self.stop()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--address", required=True)
    args = parser.parse_args()
    if not args.address.strip():
        parser.error("--address cannot be empty")
    return args


def main() -> int:
    args = parse_args()
    try:
        AgentApplication(args.address).run()
    except dbus.DBusException as error:
        emit({"type": "error", "message": str(error)})
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
