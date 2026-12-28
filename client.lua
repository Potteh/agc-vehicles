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
    print('[agcsup 0.6] Requesting model without spawning')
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
-- Each viewer renders lights from the replicated vehicle siren state.
CreateThread(function()
    while true do
        local near = {}
        local pos = GetEntityCoords(PlayerPedId())
        for _,v in ipairs(GetGamePool('CVehicle')) do
            if GetEntityModel(v)==model and #(pos-GetEntityCoords(v)) < 100 then
                near[#near+1]=v
            end
        end
        local untilTime=GetGameTimer()+500
        repeat
            local active=false
            for _,v in ipairs(near) do
                if DoesEntityExist(v) and GetEntityModel(v)==model and IsVehicleSirenOn(v) then
                    active=true
                    local phase=GetNetworkTimeAccurate()%640
                    local side=phase<320 and -1 or 1
                    if phase%160<105 then
                        local r,g,b=255,12,5
                        if side<0 then r,g,b=5,50,255 end
                        for i=1,3 do
                            local p
                            if i==1 then p=GetOffsetFromEntityInWorldCoords(v,.43*side,.319,1.351)
                            elseif i==2 then p=GetOffsetFromEntityInWorldCoords(v,.526*side,2.93,.31)
                            else p=GetOffsetFromEntityInWorldCoords(v,.58*side,-2.85,.59) end
                            DrawLightWithRange(p.x,p.y,p.z,r,g,b,i==1 and 6.0 or 3.5,4.0)
                            DrawMarker(28,p.x,p.y,p.z,0.,0.,0.,0.,0.,0.,.065,.065,.045,r,g,b,220,false,false,2,false,nil,nil,false)
                        end
                    end
                end
            end
            Wait(active and 0 or (#near>0 and 100 or 500))
        until GetGameTimer()>=untilTime
    end
end)
