local model = joaat('agcsup')
AddTextEntry('AGCSUP', 'State Police Supervisor S-01')
local function report(msg)
    print('[agcsup] '..msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end
RegisterCommand('supcheck',function()
    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        report('agcsup not registered. Check resource startup and vehicles.meta.')
        return
    end
    print('[agcsup 0.5.1] Requesting model without spawning')
    RequestModel(model)
    local start = GetGameTimer()
    while not HasModelLoaded(model) and GetGameTimer()-start < 10000 do Wait(50) end
    if HasModelLoaded(model) then
        report(('agcsup loaded. Seats reported by game: %d'):format(GetVehicleModelNumberOfSeats(model)))
    else
        report('agcsup streaming timed out. Check F8 for errors.')
    end
    SetModelAsNoLongerNeeded(model)
end,false)
CreateThread(function()
    print('[agcsup 0.5.1] Diagnostic build active. Stock handling, no supplemental lighting.')
end)
AddEventHandler('gameEventTriggered',function(name,args)
    if name ~= 'CEventNetworkPlayerEnteredVehicle' then return end
    local car=GetVehiclePedIsIn(PlayerPedId(),false)
    if car~=0 and GetEntityModel(car)==model then
        print(('[agcsup 0.5.1] Entered vehicle, plate present: %s'):format(tostring((GetVehicleNumberPlateText(car) or ''):find('%S')~=nil)))
    end
end)
