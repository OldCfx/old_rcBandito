ESX.RegisterUsableItem('rcbandito', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    xPlayer.removeInventoryItem('rcbandito', 1)
    TriggerClientEvent('old_rcBandito:startRC', source)
end)


RegisterNetEvent('old_rcBandito:returnItem', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.canCarryItem('rcbandito', 1) then
        xPlayer.addInventoryItem('rcbandito', 1)
    else
        TriggerClientEvent('esx:showNotification', source, "Inventaire plein, la RC est tombée au sol !")
    end
end)
