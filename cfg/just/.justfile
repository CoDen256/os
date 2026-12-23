rest:
  ~/os/nix/init.sh

unstow PACKAGE:
  stow --dir=$HOME/os/cfg --target=$HOME/ -D {{PACKAGE}}

restsec:
  ~/sec/init.sh

unstowsec PACKAGE:
  stow --dir $HOME/sec/home --target=$HOME/ -D {{PACKAGE}}

mvnhome:
  ~/sec/mvn.sh home
  
mvnome:
  ~/sec/mvn.sh ome

readb:
  adb kill-server
  adb start-server

reb update="":
  #!/usr/bin/env bash
  if [ "{{update}}" = "flake" ]; then
  echo -e "\033[0;32mUpdating flake...\033[0m"
  nix flake update --flake ~/os/nix
  fi
  nh os switch ~/os/nix


# bump claude-code to the newest upstream release (`just claude stable` for the promoted one)
claude channel="latest":
  #!/usr/bin/env bash
  set -euo pipefail
  B=https://downloads.claude.ai/claude-code-releases
  V=$(curl -fsSL "$B/{{channel}}")
  echo -e "\033[0;32mclaude-code -> $V\033[0m"
  curl -fsSL "$B/$V/manifest.json" -o ~/os/nix/custom/claude-code/manifest.json


dotest PROJECT TAG="latest":
    docker pull coden256/{{PROJECT}}:{{TAG}} || true
    docker run -it --entrypoint=/bin/bash coden256/{{PROJECT}}:{{TAG}} || docker run -it --entrypoint=/bin/sh coden256/{{PROJECT}}:{{TAG}}

[no-cd]
dobuild PROJECT TAG="latest":
    docker build {{PROJECT}} -t coden256/{{PROJECT}}:{{TAG}}

dorun PROJECT TAG="latest":
    docker run -d coden256/{{PROJECT}}:{{TAG}}

dopush PROJECT TAG="latest":
    docker push coden256/{{PROJECT}}:{{TAG}}

doundeploy TARGET PROJECT TAG="latest":
    #!/usr/bin/env bash
    set -euxo pipefail
    target=`ssh root@{{TARGET}} "docker ps -a -q --filter ancestor=coden256/{{PROJECT}} --format='{{{{.ID}}'"`
    echo Removing $target
    ssh root@{{TARGET}} "docker stop $target || true"
    ssh root@{{TARGET}} "docker rm $target || true"

dodeploy TARGET PROJECT TAG="latest": (doundeploy TARGET PROJECT TAG)
    ssh root@{{TARGET}} "docker pull coden256/{{PROJECT}}:{{TAG}} && docker run -d coden256/{{PROJECT}}:{{TAG}}"