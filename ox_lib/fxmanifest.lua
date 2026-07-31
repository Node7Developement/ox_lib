fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
lua54 'yes'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

name 'ox_lib'
author 'Overextended / NODE7 Development Studios'
version '3.32.3-node7-redm.8-native-choices'
license 'LGPL-3.0-or-later'
repository 'https://github.com/communityox/ox_lib'
description 'Optimized NODE7 RedM edition with dropdown-free input choices, preserved UI placements, U radial, JSON-safe NUI and NODE7 bridge.'

dependencies {
    '/server:7290',
    '/onesync',
}

ui_page 'web/build/index.html'

files {
    'init.lua',
    'resource/settings.lua',
    'imports/**/client.lua',
    'imports/**/shared.lua',
    'web/build/index.html',
    'locales/en.json',
}

shared_script 'resource/init.lua'

shared_scripts {
    'resource/**/shared.lua',
    -- 'resource/**/shared/*.lua'
}

client_scripts {
    'resource/node7_runtime.lua',
    'resource/**/client.lua',
    'resource/**/client/*.lua',
}

server_scripts {
    'resource/node7_runtime.lua',
    'imports/callback/server.lua',
    'imports/getFilesInDirectory/server.lua',
    'resource/**/server.lua',
    'resource/**/server/*.lua',
}
