fx_version "cerulean"
game "gta5"

title "Powers HUD"
description "Sistema de poderes"
author "Vector"

client_scripts {
    "client/cl.lua",
    "client/functions.lua",
    "client/threads.lua",
    "client/events.lua",
    "client/powers/*.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server/*.lua"
}

shared_scripts {
    "config.lua"
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/index.js',
    'html/reset.css',
    'html/img/*',
  }