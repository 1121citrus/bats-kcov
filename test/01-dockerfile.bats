#!/usr/bin/env bats

# test/01-dockerfile.bats — static checks on Dockerfile and README content.
#
# Copyright (C) 2026 James Hanlon [mailto:jim@hanlonsoftware.com]
# SPDX-License-Identifier: AGPL-3.0-or-later

load "test_helper"

setup() {
    repo_root=$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)
    DOCKERFILE="${repo_root}/Dockerfile"
}

@test "Dockerfile installs packages with apk" {
    run grep -F "apk add" "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile installs bats" {
    run grep -F "bats" "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile installs jq" {
    run grep -F "jq" "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile uses apk --no-cache flag" {
    run grep -F "apk add --no-cache" "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile sets WORKDIR to /code" {
    run grep -F 'WORKDIR /code' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile resets ENTRYPOINT to empty" {
    run grep -F 'ENTRYPOINT []' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile sets CMD to /bin/bash" {
    run grep -F 'CMD ["/bin/bash"]' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile uses kcov/kcov as build stage source" {
    run grep -E 'FROM kcov/kcov' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile copies bats-coverage to /usr/local/bin" {
    run grep -F 'bin/bats-coverage /usr/local/bin/bats-coverage' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "README documents SYS_PTRACE requirement" {
    run grep -F "SYS_PTRACE" "${repo_root}/README.md"
    [ "$status" -eq 0 ]
}

@test "Dockerfile does not pull packages from Alpine edge" {
    run grep -F -- '--repository=https://dl-cdn.alpinelinux.org/alpine/edge' "${DOCKERFILE}"
    [ "$status" -eq 1 ]
}

@test "Dockerfile verifies installed musl version" {
    run grep -F "apk info -v --installed musl | grep -qxF 'musl-1.2.6-r3'" \
        "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile enables pipefail before the musl version check" {
    run grep -F 'SHELL ["/bin/ash", "-o", "errexit", "-o", "pipefail", "-c"]' \
        "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}

@test "Dockerfile documents the musl CVE fix landing in the stable repo" {
    run grep -F 'is fixed in Alpine 3.24' "${DOCKERFILE}"
    [ "$status" -eq 0 ]
}
