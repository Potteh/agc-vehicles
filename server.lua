local function check()
    if GetResourceState('qbx_core') ~= 'started' then
        print('[agcsup] Qbox not running. Registry check skipped.')
        return
    end
    local ok, row = pcall(function()
        return exports.qbx_core:GetVehiclesByHash(joaat('agcsup'))
    end)
    if ok and type(row)=='table' and row.type=='automobile' then
        print('[agcsup] Registry OK: automobile. Model not spawned.')
    else
        print('[agcsup] STOP before /car. Check qbx_core/shared/vehicles.lua and restart the staging server. See QBOX.txt.')
    end
end
RegisterCommand('supregistry',function(src) if src==0 then check() end end,true)
AddEventHandler('onResourceStart',function(name)
    if name==GetCurrentResourceName() or name=='qbx_core' then SetTimeout(1500,check) end
end)
