{ config, ... }:
{
  # sops-nix secrets. Encrypted secrets live in ../../secrets/secrets.yaml
  # Edit with: sops secrets/secrets.yaml
  sops.defaultSopsFile = ../../secrets/secrets.yaml;
  sops.age.keyFile = "/home/visa/.config/sops/age/keys.txt";

  # Git credentials for HTTPS remotes (git-credential-store format).
  # Add entries with: sops secrets/secrets.yaml
  # Format (one per line):
  #   https://<user>:<token>@git.rond.cc
  #   https://<user>:<token>@codeberg.org
  sops.secrets."git-credentials" = {
    owner = "visa";
    mode = "0600";
  };
}
