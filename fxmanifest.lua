fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'sanyo'
description 'Door management system allowing players to lock and unlock doors'
version '1.0.0'

ui_page 'html/index.html'

shared_scripts {
    '@ascend-base/bridge/qb/names.lua', -- keep first
    'config.lua',
    'configs/*.lua',
    '@ascend-base/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua'
}

server_scripts {
    'server.lua',
    'admin.lua'
}

client_script 'client.lua'

files {
    'html/*.html',
    'html/*.js',
    'html/*.css',
    'html/sounds/*.ogg',
}

provide 'qb-doorlock'
