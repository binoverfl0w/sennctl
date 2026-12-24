# `sennctl serve`, version 1

For programs that want to show or change what the headphones do: a popup, a widget, a script. Start `sennctl serve`
and keep it running. It prints one JSON object a line and reads one JSON object a line. It ends when its input ends,
after making the changes it has already read. `sennctl serve --demo` does the same with simulated headphones.

The headphones accept one control connection at a time, so only keep it open while somebody is looking.

## What it prints

`hello` is always the first line.

```json
{"type":"hello","protocol":1,"audio_sink":"bluez_output.AA_BB_CC_DD_EE_FF.1","presets":[{"name":"neutral","eq_db":[0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0]}]}
```

- `audio_sink`: PipeWire's name for the headphones, or empty
- `presets`: every equalizer curve `sennctl eq` lists

`state` is everything the headphones report. It comes after every change, and about every 2 seconds.

```json
{"type":"state","done":3,"writable":true,"model":"M5AEBT Black","firmware":"6.21.5","battery":50,"charging":false,"worn":true,"codec":"aptX HD","mode":"custom","level":40,"wind":false,"settings":{"bass":false,"touch":true},"eq_db":[0.0,0.0,0.0,0.0,0.0,0.0,0.0,2.5],"multipoint":true,"devices":[{"id":"AA:BB:CC:DD:EE:FF","name":"desk","connected":true,"playing":true,"this_computer":true}]}
```

- `done`: how many of your lines it has handled. Until that reaches the number you sent, the state is older than your
  last wish.
- `writable`: false on models and firmware where `sennctl` changes nothing
- `mode`: `off`, `adaptive` or `custom`
- `level`: 0 is full noise cancelling, 50 neutral, 100 full transparency; it acts in `custom` mode
- `settings`: by the names in `sennctl help`; one the headphones will not report right now is missing
- `eq_db`: gains at 90, 325, 1.5k, 2.5k, 4.5k, 8k, 13k and 16k Hz
- `multipoint`: `null` when unknown

The first `state` comes early and has no `settings`, `eq_db` or `devices` yet, and `multipoint` is `null`.

`trouble` means the headphones could not be reached or refused something. `text` can be shown to people. It keeps
trying, except when no headphones are paired: then it ends.

```json
{"type":"trouble","done":3,"text":"the headset did not answer in time"}
```

`rejected` answers a line it did not understand. Nothing was changed, and the line counts as handled.

```json
{"type":"rejected","text":"level is a number from 0 to 100"}
```

## What it reads

```json
{"set":"mode","value":"adaptive"}
{"set":"level","value":40}
{"set":"wind","value":true}
{"set":"setting","name":"spatial","value":true}
{"set":"eq","band":2,"value":-3.5}
{"set":"multipoint","value":true}
{"set":"device","id":"AA:BB:CC:DD:EE:FF","value":false}
```

- `eq`: `band` counts from 0, the lowest; `value` is in dB, from -6 to 6
- `level` also switches to `custom` mode
- `device`: `true` connects, `false` disconnects. Refused for this computer, a playing device, or when no place is free.
- `multipoint`: `false` makes the headphones drop one of two devices, maybe this computer. Ask people twice.

Lines can be sent as fast as a slider moves: of several for the same thing, only the last is carried out.

## Changes to this format

New fields and new types of line can appear within a version, so skip what you do not know. `protocol` goes up when
something you may rely on changes.
