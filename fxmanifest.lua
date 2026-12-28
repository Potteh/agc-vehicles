fx_version 'cerulean'
game 'gta5'

author 'VVS'
description 'CyberTruckV'
version '1.0.0'

files {
    'vehicles.meta',
    'carvariations.meta',
    'handling.meta',
}

data_file 'HANDLING_FILE' 'handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'vehicles.meta'
data_file 'VEHICLE_VARIATION_FILE' 'carvariations.meta'

client_script 'names.lua'
server_script 'registry.lua'
