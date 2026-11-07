pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var outputs: Pipewire.nodes.values.filter(node => node.isSink && !node.isStream && node.audio)
  readonly property real volume: sink?.audio?.volume ?? 0
  readonly property bool muted: sink?.audio?.muted ?? false
  property string panelOwner: ""

  PwObjectTracker {
    objects: outputs
  }

  function setMuted(m) {
    setMutedFor(sink, m)
  }

  function setMutedFor(node, muted) {
    if (node?.ready && node.audio)
      node.audio.muted = muted
  }

  function setVolume(v) {
    setVolumeFor(sink, v)
  }

  function setVolumeFor(node, volume) {
    if (node?.ready && node.audio)
      node.audio.volume = Math.max(0, Math.min(1, volume))
  }

  function adjustVolume(delta) {
    setVolume(volume + delta)
  }

  function setOutput(node) {
    if (node?.ready)
      Pipewire.preferredDefaultAudioSink = node
  }

  function togglePanel(owner) {
    panelOwner = panelOwner === owner ? "" : owner
  }

  function closePanel(owner) {
    if (!owner || panelOwner === owner)
      panelOwner = ""
  }
}
