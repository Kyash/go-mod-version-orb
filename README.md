# go-mod-version

[![CircleCI Orb Version](https://badges.circleci.com/orbs/kyash/go-mod-version.svg)](https://circleci.com/developer/orbs/orb/kyash/go-mod-version)
[![MIT License](https://img.shields.io/badge/license-MIT-red.svg?style=flat)](LICENSE)

A CircleCI orb that reads the Go version from `go.mod`.

The orb passes the version to your CircleCI pipeline. You can use it to
choose a Go Docker image without writing the version in your CircleCI
configuration.

## Features

- Reads the Go version from `go.mod`.
- Uses the `toolchain` version when it is available.
- Uses the `go` version when `toolchain` is missing or set to `default`.
- Passes the version to the continuation configuration as a pipeline parameter.

## Requirements

- CircleCI Dynamic Configuration must be enabled for your project.
- Your repository must have a `go.mod` file.

## Example

Create `.circleci/config.yml`:

```yaml
version: 2.1
setup: true

orbs:
  go-version: kyash/go-mod-version@1.0.0

workflows:
  setup:
    jobs:
      - go-version/prepare
```

Create `.circleci/continue_config.yml`:

```yaml
version: 2.1

parameters:
  go-version:
    type: string
    default: ""

jobs:
  build:
    docker:
      - image: cimg/go:<< pipeline.parameters.go-version >>
    steps:
      - checkout
      - run: go version
      - run: go build ./...

workflows:
  build:
    jobs:
      - build
```

For example, if your `go.mod` contains:

```go
go 1.26.0

toolchain go1.26.10
```

The orb passes `1.26.10` to the continuation configuration.
The `build` job then uses `cimg/go:1.26.10`.

### Custom continuation configuration

The `prepare` job uses `.circleci/continue_config.yml` by default. With an Orb
version that supports `configuration-path`, pass a path relative to the
repository root in the setup workflow:

```yaml
workflows:
  setup:
    jobs:
      - go-version/prepare:
          configuration-path: .circleci/workflows/build.yml
```

## Contributing

Contributions are welcome!

If you find a bug or have an idea, please open an issue or a pull request.

## License

[MIT License](LICENSE)

Copyright (c) 2026 Kyash
