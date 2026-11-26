<!--
Copyright (c) 2026 Joseph Hale
SPDX-License-Identifier: MPL-2.0
-->

<div align="center">

# filelike

List the files of a repository that are written in a language.

<!-- BADGES -->
[![License: MPL-2.0](https://badgen.net/github/license/thehale/filelike)](https://github.com/thehale/filelike/blob/main/LICENSE)
[![Sponsor thehale on GitHub](https://badgen.net/badge/icon/Sponsor/pink?icon=github&label)](https://github.com/sponsors/thehale)
[![Joseph Hale's software engineering blog](https://jhale.dev/badges/website.svg)](https://jhale.dev)
[![Follow Joseph Hale on LinkedIn](https://jhale.dev/badges/follow.svg)](https://www.linkedin.com/comm/mynetwork/discovery-see-all?usecase=PEOPLE_FOLLOWS&followMember=thehale)
</div>

```console
$ filelike bash
bin/ci
bin/lib/tools
lib/deploy.sh
```

## Quickstart

### Installation

Use mise

```bash
mise use github:thehale/filelike
```

Or drop it somewhere on your `PATH`:

```bash
curl -o ~/.local/bin/filelike \
  https://raw.githubusercontent.com/thehale/filelike/main/src/filelike

chmod +x ~/.local/bin/filelike
```

### Usage

Name the languages, and pipe the list into the tool that checks them.

```bash
filelike bash | xargs shellcheck
filelike bash bats | xargs grep -n TODO
filelike markdown | xargs markdownlint-cli2
```

It lists what git would commit: tracked files and untracked ones that are not
ignored, less files deleted from the working tree and anything under a
`vendor/` directory. The list is sorted, one path per line.

`bash` selects `.sh` and `.bash` files and files whose shebang runs bash,
and `markdown` selects `.md` and `.markdown` files. Any other language is
taken as a file extension, so `filelike yaml` lists the `.yaml` files.

## Development

```bash
bin/setup  # Install the tools
bin/ci     # Run the checks
bin/ci --fix  # Fix what can be fixed automatically
```

`bin/ci` checks this repository with its own `src/filelike`. `bin/publish`
pushes the version tag on `main` and releases `src/filelike` as
`filelike.tar.gz`, which is the archive mise installs.

## License

Copyright (c) 2026 Joseph Hale, All Rights Reserved

Provided under the terms of the [Mozilla Public License, version 2.0](./LICENSE)

<details>

<summary><b>What does the MPL-2.0 license allow/require?</b></summary>

### TL;DR

You can use files from this project in both open source and proprietary
applications, provided you include the above attribution. However, if
you modify any code in this project, or copy blocks of it into your own
code, you must publicly share the resulting files (note, not your whole
program) under the MPL-2.0. The best way to do this is via a Pull
Request back into this project.

If you have any other questions, you may also find Mozilla's [official
FAQ](https://www.mozilla.org/en-US/MPL/2.0/FAQ/) for the MPL-2.0 license
insightful.

If you dislike this license, you can contact me about negotiating a paid
contract with different terms.

**Disclaimer:** This TL;DR is just a summary. All legal questions
regarding usage of this project must be handled according to the
official terms specified in the `LICENSE` file.

### Why the MPL-2.0 license?

I believe that an open-source software license should ensure that code
can be used everywhere.

Strict copyleft licenses, like the GPL family of licenses, fail to
fulfill that vision because they only permit code to be used in other
GPL-licensed projects. Permissive licenses, like the MIT and Apache
licenses, allow code to be used everywhere but fail to prevent
proprietary or GPL-licensed projects from limiting access to any
improvements they make.

In contrast, the MPL-2.0 license allows code to be used in any software
project, while ensuring that any improvements remain available for
everyone.

</details>
