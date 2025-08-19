terraform {
  required_providers {
    fly = {
      source = "fly-apps/fly"
      version = "0.0.16"
    }
  }
}

provider "fly" {}



resource "fly_app" "minecraft" {
  name = "flymcapp"
  org  = "personal"
}

resource "fly_volume" "mcVolume" {
  app    = "flymcapp"
  name   = "mcVolume"
  size   = 15
  region = "iad"

  depends_on = [fly_app.minecraft]
}

resource "fly_ip" "mcIP" {
  app  = "flymcapp"
  type = "v4"

  depends_on = [fly_app.minecraft]
}

resource "fly_machine" "mcServer" {
  name   = "mc-server"
  region = "iad"
  app    = "flymcapp"
  image  = "itzg/minecraft-server:latest"

  env = {
    EULA                    = "TRUE"

    TYPE                    = "NEOFORGE"
    VERSION                 = "1.20.1"
    NEOFORGE_VERSION        = "47.1.106"
    PACKWIZ_URL             = "https://raw.githubusercontent.com/PumpkinPie314/minecraft-servers/refs/heads/main/packwiz/pack.toml"
    SERVER_NAME             = "Slumberland"
    MOTD                    = "Welcome to Slumberland - the minecraft roleplaying experience for whimsical sleepers"
    USE_MEOWICE_FLAGS       = "TRUE"
    ENABLE_ROLLING_LOGS     = "TRUE"

    ENABLE_AUTOSTOP         = "TRUE"
    AUTOSTOP_TIMEOUT_EST    = 120
    AUTOSTOP_TIMEOUT_INIT   = 120
    MEMORY                  = "7G"
    AUTOSTOP_PKILL_USE_SUDO = "TRUE"
  }

  services = [
    {
      ports = [
        {
          port = 25565
        }
      ]
      protocol      = "tcp"
      internal_port = 25565
    }
  ]

  mounts = [
    { path   = "/data"
      volume = fly_volume.mcVolume.id
    }
  ]

  cpus      = 2
  cputype  = "performance"
  memorymb  = 8192

  depends_on = [fly_volume.mcVolume, fly_app.minecraft]
}