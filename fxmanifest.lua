fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'vanta-spawn'
author 'Vanta Core'
description 'Spawn location selector for Vanta Core, forked from qb-spawn'
version '1.0.0'
repository 'https://github.com/Vanta-Core-FiveM/vanta-spawn'

-- Lets resources that depend on qb-spawn run with this one instead.
provide 'qb-spawn'

shared_scripts {
    '@vanta-core/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua',
}

client_script 'client.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/vanta.css',
    'html/spawn.css',
    'html/icons.js',
    'html/app.js',
}

dependency 'vanta-core'
