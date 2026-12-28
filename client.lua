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
    print('[agcsup 0.7] Requesting model without spawning')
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

local function modeOf(v)
    local mode=Entity(v).state[SaspKey]
    return SaspValid(mode) and mode or 'response'
end
RegisterNetEvent('agc_sasp:confirmed',function(mode)
    if SaspValid(mode) then report('SASP pattern: '..mode..' | Uses vehicle siren switch') end
end)
RegisterCommand('suppattern',function(_,args)
    local ped=PlayerPedId()
    local v=GetVehiclePedIsIn(ped,false)
    if v==0 or GetEntityModel(v)~=model or GetPedInVehicleSeat(v,-1)~=ped then
        return report('Use the driver seat of S-01.')
    end
    local mode=args[1] and args[1]:lower()
    if not mode then
        local current=modeOf(v)
        for i,name in ipairs(SaspModes) do
            if current==name then mode=SaspModes[i%#SaspModes+1] break end
        end
    end
    if not SaspValid(mode) then return report(table.concat(SaspModes,' / ')) end
    TriggerServerEvent('agc_sasp:setPattern',mode)
end,false)
RegisterKeyMapping('suppattern','SASP | Cycle supplemental lights','keyboard','')
local hidden=GetResourceKvpInt('hideSaspEffects')==1
RegisterCommand('supvisuals',function()
    hidden=not hidden
    SetResourceKvpInt('hideSaspEffects',hidden and 1 or 0)
    report(hidden and 'Extra SASP lighting hidden locally' or 'Extra SASP lighting visible locally')
end,false)

local nearby={}
CreateThread(function()
    while true do
        local nextList={}
        if not hidden then
            local pos=GetEntityCoords(PlayerPedId())
            for _,v in ipairs(GetGamePool('CVehicle')) do
                if GetEntityModel(v)==model then
                    local distance=#(pos-GetEntityCoords(v))
                    if distance<110 then
                        nextList[#nextList+1]={v=v,mode=modeOf(v),close=distance<48}
                    end
                end
            end
        end
        nearby=nextList
        Wait(350)
    end
end)

local function flash(v,side,mode,ms,close)
    local mask,front,rear,power=SaspPhase(mode,ms,side)
    if mask==0 and not front and not rear then return end
    local r,g,b=255,14,6
    if side<0 then r,g,b=8,64,255 end
    local function lamp(x,y,z,size,range)
        local p=GetOffsetFromEntityInWorldCoords(v,x*side,y,z)
        DrawMarker(28,p.x,p.y,p.z,0.,0.,0.,0.,0.,0.,size,.049,.042,r,g,b,
            math.floor(242*power),false,false,2,false,nil,nil,false)
        if close and range then
            DrawLightWithRange(p.x,p.y,p.z,r,g,b,range,4.0*power)
        end
    end
    if mask~=0 then
        if close then
            for i=0,4 do
                if (mask & (1<<i))~=0 then
                    lamp(.07+.135*i,.319,1.35,.063,i==(mask==10 and 1 or 2) and 5.5 or nil)
                end
            end
        else lamp(.35,.319,1.35,.15) end
    end
    if front then lamp(.526,2.93,.31,.052,3.0) end
    if rear then lamp(.58,-2.85,.59,.126,3.8) end
end
CreateThread(function()
    while true do
        local active=false
        if not hidden and #nearby>0 then
            local ms=GetNetworkTimeAccurate()
            for _,item in ipairs(nearby) do
                local v=item.v
                if item.mode~='off' and DoesEntityExist(v) and GetEntityModel(v)==model and IsVehicleSirenOn(v) then
                    active=true
                    flash(v,-1,item.mode,ms,item.close)
                    flash(v,1,item.mode,ms,item.close)
                end
            end
        end
        Wait(active and 0 or 100)
    end
end)
