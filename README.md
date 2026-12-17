# termux-music-player

a bash music player for Termux. it plays local audio files and displays synced lyrics from LRCLIB in the terminal. lyrics are cached locally, so previously fetched tracks can still show lyrics offline.

MP3 playback can use the optional `mpg123` backend for more precise playback timing. other formats use `termux-media-player`.

## features

- plays local music files.
- reads tags from ID3, FLAC/Vorbis, Ogg/Opus, MP4/M4A, and WAV files. falls back to the filename when metadata is missing.
- fetches synced lyrics from LRCLIB and caches them as LRC files.
- lets you pick a different lyric result when the automatic match is wrong.
- displays lyrics with karaoke or spotlight highlighting.
- supports character, word, and heuristic syllable highlighting.
- supports global and per-track lyric offsets.
- fetches lyrics for a whole directory without playing the files.
- includes `music-clone` for copying music from Android Downloads to `~/Music`.

## requirements

the player is intended to run in Bash on Termux.

`setup.sh` checks the required command-line tools. to install them through Termux, run:

~~~bash
bash setup.sh --install-deps
~~~

playback requires `termux-media-player`. on builds that do not include it, install the Termux:API package and the Termux:API app from the same source as your Termux installation:

~~~bash
pkg install termux-api
~~~

`mpg123` is optional. it handles MP3 files only and is not installed by the setup script:

~~~bash
pkg install mpg123
~~~

## installation

clone the repository and run the setup script:

~~~bash
git clone https://github.com/deitzu/termux-music-player.git
cd termux-music-player
bash setup.sh
~~~

setup installs `termux-music-player` and `music-clone` into Termux's `bin` directory. it also adds these aliases to `~/.bashrc`:

~~~bash
alias music='termux-music-player'
alias mclone='music-clone'
alias mwatch='music-clone --watch'
alias mlyrics='termux-music-player --fetch-all'
~~~

reload Bash to use them:

~~~bash
source ~/.bashrc
~~~

## usage

play a track:

~~~bash
music ~/Music/song.mp3
~~~

the full command works too:

~~~bash
termux-music-player ~/Music/song.mp3
~~~

### playback options

~~~bash
music ~/Music/song.mp3 --offset -300
music ~/Music/song.mp3 --player mpg123
music ~/Music/song.mp3 --start-at 90s
music ~/Music/song.mp3 --start-at 2m30s
music ~/Music/song.mp3 --color never
music ~/Music/song.mp3 --lyric-unit syllable --lyric-style spotlight
~~~

| option | description |
|---|---|
| `--offset MS` | shifts lyrics by the given number of milliseconds. positive values delay lyrics; negative values move them earlier. an explicit offset is saved for that track. |
| `--player auto` | uses `mpg123` for MP3 when installed, otherwise uses `termux-media-player`. |
| `--player termux` | uses `termux-media-player` even for MP3 files. |
| `--player mpg123` | forces the `mpg123` backend. the input must be an MP3 file. |
| `--start-at TIME`, `--seek TIME` | starts an MP3 at the given position. accepts seconds (`90s`), minutes (`2m30s`), or hours (`1h2m3s`). requires `mpg123`. |
| `--color auto` | uses colors when output is a terminal and `NO_COLOR` is unset. |
| `--color always` | keeps color codes when output is redirected. the lyric animation still needs a terminal. |
| `--color never`, `--no-color` | disables colors and the in-place lyric animation. |
| `--lyric-unit char` | highlights one character at a time. this is the default. |
| `--lyric-unit word` | highlights one word at a time. |
| `--lyric-unit syllable` | uses a heuristic to split and highlight syllables. |
| `--lyric-style karaoke` | keeps the sung part highlighted and dims the upcoming part. this is the default. |
| `--lyric-style spotlight` | shows the full line normally and highlights only the active part. |
| `--fetch-all DIR` | fetches lyrics for supported music files in a directory without playing them. defaults to `~/Music`. |
| `--force` | with `--fetch-all`, fetches lyrics again even when a cache entry exists. |
| `--select-lyrics` | opens the manual lyric picker for the current track. |

### choosing lyrics manually

when the automatic match is wrong or missing, run:

~~~bash
music ~/Music/song.mp3 --select-lyrics
~~~

the picker lets you edit the title, artist, and album used for the LRCLIB search. press Enter to keep a field. enter `-` to leave the artist or album out of the search.

matching results show their title, artist, album, and duration. choose a result number to save its synced lyrics, or enter `0` to cancel. this replaces the track's current lyric cache. the edits only affect the search; local metadata and the cache key stay the same.

the picker is interactive and cannot be used with `--fetch-all`.

### fetching lyrics in bulk

fetch lyrics for `~/Music`:

~~~bash
mlyrics
~~~

use another directory:

~~~bash
music --fetch-all ~/Music
~~~

fetch again even when lyrics are already cached:

~~~bash
music --fetch-all ~/Music --force
~~~

## lyrics

LRCLIB usually provides one timestamp per lyric line, not per word. the player estimates the progress within a line using the time until the next timestamp, up to `LYRIC_SWEEP_MAX_MS`. word- and character-level highlighting are therefore visual estimates, not exact karaoke timing.

the highlight can move by character, word, or syllable. syllable splitting is heuristic and supports Indonesian by default. set `LYRIC_SYLLABLE_LANG=en` to use the English rules instead. unusual words may still be split incorrectly.

the two display styles work a little differently:

- `karaoke`: the sung part stays highlighted while the upcoming text is dimmed.
- `spotlight`: the whole line stays in the normal color and only the active part is highlighted.

the in-place animation needs a terminal. set `LYRIC_SWEEP=0` to print each line once instead. lines wider than the terminal are printed without the animation.

## playback backends

### termux-media-player

uses the Android media playback interface through `termux-media-player`. supported formats depend on the Android media stack. playback position is reported in whole seconds, so the player estimates timing between updates using the local clock.

### mpg123

an optional backend that runs inside Termux. it supports MP3 only and reports fractional-second playback position, which makes lyric timing smoother. it also enables `--start-at` / `--seek`.

`PLAYER=auto` selects `mpg123` for MP3 when it is installed. other files use `termux-media-player`.

## configuration

the config file is:

~~~text
~/.config/termux-music-player/config
~~~

setup creates it if it does not exist. the repository also includes `config.example`.

| setting | default | description |
|---|---:|---|
| `SUBTITLE_OFFSET_MS` | `0` | global lyric offset in milliseconds. a saved per-track offset takes priority. |
| `POLL_INTERVAL` | `0.20` | interval between playback-position checks, in seconds. smaller values use more CPU. |
| `LRCLIB_TIMEOUT` | `15` | maximum time for an LRCLIB request, in seconds. |
| `PLAYER` | `auto` | playback backend: `auto`, `termux`, or `mpg123`. |
| `COLOR` | `auto` | color mode: `auto`, `always`, or `never`. |
| `LYRIC_SWEEP` | `1` | set to `0` to print each lyric line once instead of animating it. |
| `LYRIC_SWEEP_MAX_MS` | `5000` | maximum estimated animation time for one lyric line. |
| `LYRIC_UNIT` | `char` | highlight unit: `char`, `word`, or `syllable`. |
| `LYRIC_SYLLABLE_LANG` | `id` | syllable rules: `id` or `en`. |
| `LYRIC_STYLE` | `karaoke` | highlight style: `karaoke` or `spotlight`. |
| `LYRIC_HI_COLOR` | `87` | 256-color code for the active part. |
| `LYRIC_LO_COLOR` | `240` | 256-color code for the upcoming part. |
| `LYRIC_DONE_COLOR` | `250` | 256-color code for completed lines. |

CLI options override config values for the current run. an explicit `--offset` is saved under:

~~~text
~/.cache/termux-music-player/offsets/
~~~

## lyric lookup and cache

the player first checks the local cache. when there is no cached result, it queries LRCLIB using the track metadata. if the direct lookup does not return synced lyrics, it retries without the album and then tries search queries with different title/artist combinations.

the automatic search fallback only accepts a result when both the normalized title and artist match the local metadata. only `syncedLyrics` is cached, since the player needs timestamps to display lyrics.

lyrics are stored under:

~~~text
~/.cache/termux-music-player/lyrics/
~~~

the cache key uses the artist, title, and album. cached lyrics can be reused offline. use `--select-lyrics` to replace one result manually, or `--force` with `--fetch-all` to fetch again in bulk.

## music-clone

`music-clone` copies supported music files from Android Downloads into `~/Music` by default. it keeps the directory structure, skips non-music files, and only replaces an existing file when the source is newer.

the source directory is detected automatically. you can also set it manually.

~~~bash
mclone
mwatch
mclone --watch --interval 10
music-clone --source ~/storage/downloads --dest ~/Music
~~~

| option | description |
|---|---|
| `--watch` | keeps scanning for new or updated music files. |
| `--interval SEC` | time between scans in watch mode. defaults to `5` seconds. |
| `--source DIR` | sets the Downloads directory to scan. |
| `--dest DIR` | sets the destination directory. defaults to `~/Music`. |
| `-h`, `--help` | shows the available options. |

run `music-clone --help` for the command's help output.
