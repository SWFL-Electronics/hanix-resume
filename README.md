# Resume HaNix application

This repository packages the existing resume website without changing its
content. The flake exports the `hanix.resume` application contract, its NixOS
module, a read-only static server, and a check for the original site assets.
The scheduler owns `resume.service`; Caddy publishes the configured hostname
through the cluster VIP. The site has no persistent runtime state.
