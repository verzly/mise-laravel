# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Initial vfox-based Laravel CLI plugin for mise.
- Installation of official Laravel CLI releases on supported platforms.
- Global and project-specific CLI version management.
- Side-by-side installation of multiple CLI versions.
- Release discovery and SHA-256 verification of published assets.
- Generated `cache` branch for rate-limit-free version discovery, with GitHub API fallback.
- Unit tests for version resolution, platform mapping, cache parsing, and release parsing.
- Cross-platform installation smoke tests and a manual release workflow.
