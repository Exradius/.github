<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Exradius/.github/main/brand/logo-dark.svg">
    <img src="https://raw.githubusercontent.com/Exradius/.github/main/brand/logo-light.svg" alt="Exradius logo" width="96">
  </picture>
</p>

<h1 align="center">Exradius</h1>

<p align="center"><strong>Run AI coding agents on your own codebases, in isolated workstations on your own Kubernetes.</strong></p>

A task names a project and an agent. Exradius reads the project's config repository, runs the
agent in one hardened pod with the project's code, services and connections, and reports its
status, questions and result. Tickets, chat and CI stay where they are: bridges connect them.

| Repository | What it holds |
|---|---|
| [exradius](https://github.com/exradius/exradius) | The core: API and worker, operator, egress proxy, image builder, panel and Helm chart |
| [bridges](https://github.com/exradius/bridges) | The integration layer: the bridge kit, Jira, GitHub issues and Exradius Desk |
| [skills](https://github.com/exradius/skills) | The Claude Code plugin that writes, updates and explains a project's `exradius.yaml` |
| [terraform](https://github.com/exradius/terraform) | The cloud infrastructure of an install on AWS, Google Cloud or Azure |

Exradius is alpha software: it is not released for production use yet.
