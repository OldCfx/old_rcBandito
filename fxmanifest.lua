fx_version 'cerulean'
game 'gta5'
name "old_rcBandito"
description "rcbandito"
author "OldMoney"
version "1.0.0"

shared_scripts {
	'@es_extended/imports.lua',
	'shared/*.lua'
}

client_scripts {
	'client/*.lua'
}

server_scripts {
	'server/*.lua'
}

dependencies {
	'es_extended',
	'ox_inventory'
}
