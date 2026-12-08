# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- **Breaking**: `Client.init()`'s `ConnectionConfig` now carries `auth: http:BearerTokenConfig`, so the secret API key is supplied once at client construction (`check new ({auth: {token: apiKey}})`) instead of as an `authorization` field on every remote call's headers record. `x-apideck-app-id` stays a required per-call header, alongside `x-apideck-consumer-id` (required) and `x-apideck-service-id` (optional).

## [2.0.0] - 2026-11-20

### Changed

- Regenerated the connector from the Apideck Lead OpenAPI specification (version 10.63.0), exposing `listLeads`, `createLead`, `getLead`, `updateLead` and `deleteLead` as remote methods.
