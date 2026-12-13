# act-runner

A container image for running GitHub workflows locally with [`act`](https://github.com/nektos/act).

It is `catthehacker/ubuntu:act-latest` (act's **medium** image, about 0.5 GB) pinned by digest, with `shellcheck` added.

## Use

In a repository's `.actrc`:

```
-P ubuntu-latest=ghcr.io/oberiworks-open/act-runner:1
--pull=false
```

## Why this size

- The "Micro" image is `node:*-slim`. It has no `sudo`, so jobs that need it fail.
- The "Large" image (`catthehacker/ubuntu:full-*`) is about 18 GB compressed.

## Changing it

Edit the `Containerfile` and open a pull request, which builds the image without publishing it. Merging to `main` publishes it. The base is pinned by digest, so an upstream rebuild changes nothing until the digest here is updated.

To build it locally:

```
podman build --format docker -t localhost/act-runner:1 -f Containerfile .
```

## Licence

Apache-2.0. See [LICENSE](LICENSE).
