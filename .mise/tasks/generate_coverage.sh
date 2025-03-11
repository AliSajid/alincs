#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2024 - 2025 Ali Sajid Imami
#
# SPDX-License-Identifier: Apache-2.0
# SPDX-License-Identifier: MIT

#MISE description="Generate test coverage data compatible with code coverage services"
#MISE depends=["test]

cargo llvm-cov --no-report nextest --config-file nextest.toml
cargo llvm-cov --no-report --doc
cargo llvm-cov report --doctests --lcov --output-path lcov.info
