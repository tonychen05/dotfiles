pragma Singleton

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool available: adapter !== null && adapter !== undefined
  readonly property bool powered: adapter?.enabled ?? false
  readonly property bool discovering: adapter?.discovering ?? false
  readonly property bool connected: rows.some(row => row.connected)

  // The list model deliberately contains only primitives. Devices can disappear
  // from BlueZ at any point during discovery, so actions resolve by address.
  readonly property var rows: (adapter?.devices.values ?? [])
    .map(device => snapshot(device))
    .sort(compareRows)
  readonly property var connectedRows: rows.filter(row => row.connected)
  readonly property var pairedRows: rows.filter(row => row.paired && !row.connected)
  readonly property var availableRows: rows.filter(row => !row.paired && !row.connected)

  property string panelOwner: ""
  readonly property bool panelOpen: panelOwner !== ""
  property bool discoveryOwned: false
  property var discoveryAdapter: null
  property var pendingActions: ({})
  property string errorMessage: ""
  property var authPrompt: null

  property string pairingAddress: ""
  property bool agentReady: false
  property bool stoppingAgent: false

  function snapshot(device) {
    return {
      address: device.address,
      name: device.name || device.deviceName || device.address,
      icon: device.icon || "bluetooth",
      connected: device.connected,
      paired: device.paired,
      bonded: device.bonded,
      pairing: device.pairing,
      trusted: device.trusted,
      batteryAvailable: device.batteryAvailable,
      batteryPercent: device.batteryAvailable ? Math.round(device.battery * 100) : -1,
      state: BluetoothDeviceState.toString(device.state)
    }
  }

  function compareRows(left, right) {
    const leftName = left.name.toLocaleLowerCase()
    const rightName = right.name.toLocaleLowerCase()
    if (leftName < rightName)
      return -1
    if (leftName > rightName)
      return 1
    return left.address.localeCompare(right.address)
  }

  function resolveDevice(address) {
    const wanted = address.toUpperCase()
    return (adapter?.devices.values ?? []).find(device => device.address.toUpperCase() === wanted) ?? null
  }

  function rowFor(address) {
    const wanted = address.toUpperCase()
    return rows.find(row => row.address.toUpperCase() === wanted) ?? null
  }

  function setPowered(enabled) {
    clearError()
    if (!adapter) {
      showError("No Bluetooth adapter is available")
      return
    }
    adapter.enabled = enabled
    if (!enabled) {
      stopDiscovery()
      cancelPairing("Bluetooth was turned off")
    }
  }

  function togglePanel(owner) {
    if (panelOwner === owner)
      closePanel(owner)
    else
      openPanel(owner)
  }

  function openPanel(owner) {
    panelOwner = owner
    clearError()
    startDiscovery()
  }

  function closePanel(owner) {
    if (owner && panelOwner !== owner)
      return
    panelOwner = ""
    stopDiscovery()
    if (pairingAddress !== "")
      cancelPairing("")
  }

  function startDiscovery() {
    if (!panelOpen || !adapter || !powered)
      return
    if (!adapter.discovering) {
      discoveryOwned = true
      discoveryAdapter = adapter
      adapter.discovering = true
    }
  }

  function stopDiscovery() {
    if (discoveryOwned && discoveryAdapter?.discovering)
      discoveryAdapter.discovering = false
    discoveryOwned = false
    discoveryAdapter = null
  }

  function activateDevice(address) {
    const row = rowFor(address)
    if (!row || isPending(address))
      return

    clearError()
    if (row.connected) {
      const device = resolveDevice(address)
      if (!device) {
        showError("That device is no longer available")
        return
      }
      beginPending(address, "disconnect")
      device.disconnect()
    } else if (row.paired) {
      const device = resolveDevice(address)
      if (!device) {
        showError("That device is no longer available")
        return
      }
      beginPending(address, "connect")
      device.connect()
    } else {
      beginPairing(address)
    }
  }

  function forgetDevice(address) {
    if (isPending(address))
      return
    const device = resolveDevice(address)
    if (!device) {
      showError("That device is no longer available")
      return
    }
    clearError()
    beginPending(address, "forget")
    device.forget()
  }

  function beginPairing(address) {
    if (pairingAddress !== "" || agentProcess.running || isPending(address))
      return
    const device = resolveDevice(address)
    if (!device) {
      showError("That device is no longer available")
      return
    }

    clearError()
    pairingAddress = address
    agentReady = false
    stoppingAgent = false
    authPrompt = null
    beginPending(address, "pair")
    agentProcess.exec(["python3", Quickshell.shellPath("scripts/bluetooth_agent.py"), "--address", address])
  }

  function cancelPairing(message) {
    if (pairingAddress === "")
      return
    const address = pairingAddress
    const device = resolveDevice(address)
    if (device?.pairing)
      device.cancelPair()
    if (agentProcess.running) {
      const promptKind = authPrompt?.kind ?? ""
      const promptNeedsResponse = promptKind === "pin"
        || promptKind === "passkey"
        || promptKind === "confirmation"
        || promptKind === "authorization"
      if (promptNeedsResponse)
        agentProcess.write(JSON.stringify({ type: "reject" }) + "\n")
      stopAgent()
    }
    authPrompt = null
    pairingAddress = ""
    endPending(address)
    if (message)
      showError(message)
  }

  function respondToPrompt(type, value) {
    if (!agentProcess.running || !authPrompt)
      return
    const response = { type: type }
    if (type === "pin")
      response.pin = value
    else if (type === "passkey")
      response.passkey = value
    agentProcess.write(JSON.stringify(response) + "\n")
    authPrompt = null
  }

  function stopAgent() {
    if (!agentProcess.running)
      return
    stoppingAgent = true
    agentProcess.write(JSON.stringify({ type: "stop" }) + "\n")
    agentStopTimer.restart()
  }

  function beginPending(address, kind) {
    const next = Object.assign({}, pendingActions)
    next[address] = { kind: kind, started: Date.now(), observedPairing: false }
    pendingActions = next
  }

  function endPending(address) {
    if (pendingActions[address] === undefined)
      return
    const next = Object.assign({}, pendingActions)
    delete next[address]
    pendingActions = next
  }

  function isPending(address) {
    return pendingActions[address] !== undefined
  }

  function pendingKind(address) {
    return pendingActions[address]?.kind ?? ""
  }

  function clearError() {
    errorMessage = ""
    errorTimer.stop()
  }

  function showError(message) {
    errorMessage = message
    errorTimer.restart()
  }

  function reconcilePending() {
    for (const address of Object.keys(pendingActions)) {
      const action = pendingActions[address]
      const row = rowFor(address)
      if (action.kind === "connect" && row?.connected)
        endPending(address)
      else if (action.kind === "disconnect" && row && !row.connected)
        endPending(address)
      else if (action.kind === "forget" && (!row || !row.paired))
        endPending(address)
      else if (action.kind === "pair" && row?.paired)
        finishPairing(address)
      else if (action.kind === "pair" && row?.pairing && !action.observedPairing) {
        const next = Object.assign({}, pendingActions)
        next[address] = Object.assign({}, action, { observedPairing: true })
        pendingActions = next
      } else if (action.kind === "pair" && action.observedPairing && row && !row.pairing)
        failPairing("Pairing was rejected or failed")
    }
  }

  function finishPairing(address) {
    const device = resolveDevice(address)
    if (!device) {
      failPairing("The paired device disappeared")
      return
    }
    device.trusted = true
    device.connect()
    pairingAddress = ""
    authPrompt = null
    stopAgent()
    beginPending(address, "connect")
  }

  function failPairing(message) {
    const address = pairingAddress
    pairingAddress = ""
    authPrompt = null
    if (address)
      endPending(address)
    stopAgent()
    showError(message)
  }

  onRowsChanged: reconcilePending()

  onPoweredChanged: {
    if (powered)
      startDiscovery()
    else {
      stopDiscovery()
      if (pairingAddress !== "")
        cancelPairing("Bluetooth was turned off")
    }
  }

  onAdapterChanged: {
    stopDiscovery()
    if (!adapter) {
      panelOwner = ""
      if (pairingAddress !== "")
        cancelPairing("The Bluetooth adapter was removed")
    } else {
      startDiscovery()
    }
  }

  Timer {
    interval: 1000
    repeat: true
    running: Object.keys(root.pendingActions).length > 0
    onTriggered: {
      const now = Date.now()
      for (const address of Object.keys(root.pendingActions)) {
        if (now - root.pendingActions[address].started >= 20000) {
          const kind = root.pendingActions[address].kind
          if (kind === "pair" && root.pairingAddress === address)
            root.cancelPairing("Pairing timed out")
          else {
            root.endPending(address)
            root.showError("Bluetooth " + kind + " timed out")
          }
        }
      }
    }
  }

  Timer {
    id: errorTimer
    interval: 6000
    onTriggered: root.errorMessage = ""
  }

  Timer {
    id: agentStopTimer
    interval: 750
    onTriggered: {
      if (agentProcess.running)
        agentProcess.running = false
    }
  }

  Process {
    id: agentProcess
    stdinEnabled: true

    stdout: SplitParser {
      onRead: data => {
        let event
        try {
          event = JSON.parse(data)
        } catch (error) {
          root.failPairing("Bluetooth agent sent an invalid response")
          return
        }

        if (event.type === "ready") {
          root.agentReady = true
          const device = root.resolveDevice(root.pairingAddress)
          if (!device)
            root.failPairing("That device is no longer available")
          else
            device.pair()
        } else if (event.type === "prompt") {
          root.authPrompt = event
        } else if (event.type === "cancelled") {
          root.authPrompt = null
        } else if (event.type === "error") {
          root.failPairing(event.message || "Bluetooth authentication failed")
        }
      }
    }

    stderr: SplitParser {
      onRead: data => console.warn("Bluetooth agent:", data)
    }

    onExited: (exitCode, exitStatus) => {
      agentStopTimer.stop()
      const expected = root.stoppingAgent
      root.stoppingAgent = false
      root.agentReady = false
      if (!expected && root.pairingAddress !== "")
        root.failPairing("Bluetooth authentication agent stopped")
    }
  }

  Component.onDestruction: {
    stopDiscovery()
    if (pairingAddress !== "")
      cancelPairing("")
  }
}
