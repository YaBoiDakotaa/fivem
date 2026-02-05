fx_version 'cerulean'
game 'gta5'

author 'qbx_garage'
description 'QBX Garage - improved garage system'

shared_script 'config.lua'

server_script 'server/main.lua'
client_script 'client/main.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/app.js',
    'html/style.css'
}

dependency 'qbx_core'
