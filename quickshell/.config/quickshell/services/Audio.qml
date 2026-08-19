pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  readonly property var  sink:   Pipewire.defaultAudioSink
  readonly property real volume: sink?.audio?.volume ?? 0
  readonly property bool muted:  sink?.audio?.muted  ?? false

  PwObjectTracker {
    objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
  }

  function setMuted(m) {
    if (sink?.ready && sink?.audio) sink.audio.muted = m
  }

  function setVolume(v) {
    if (sink?.ready && sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, v))
  }

  function adjustVolume(delta) {
    if (sink?.ready && sink?.audio) sink.audio.volume = Math.max(0, Math.min(1, volume + delta))
  }
}
