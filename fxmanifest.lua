fx_version 'cerulean'
game 'gta5'

author 'VVS (vehicle), AGC (SASP conversion)'
description 'SASP Supervisor S-01'
version '0.7.1'

files {
    'vehicles.meta',
    'carvariations.meta',
    'handling.meta',
}

data_file 'HANDLING_FILE' 'handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'vehicles.meta'
data_file 'VEHICLE_VARIATION_FILE' 'carvariations.meta'

shared_script 'patterns.lua'
client_script 'siren.lua'
client_script 'client.lua'
server_script 'registry.lua'
