# Offline Installation Runbook

The source ZIP is not a complete offline installation bundle. A complete bundle must be assembled on an approved connected build system and include the signed source/application artifact, exact Node package store or built application image, PostgreSQL image, monitoring images, malware-scanner dependencies where applicable, SBOMs, licenses, checksums and signatures.

Transfer media must be inventoried, encrypted, malware-scanned and controlled. On the isolated target, verify every signature and checksum before importing images or packages. Record source, version, digest, reviewer and installation result. Do not copy development secrets or signing private keys. Production image export/import has not been performed in this workspace because Docker is unavailable.
