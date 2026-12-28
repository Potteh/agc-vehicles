-- Run from the resource directory with Lua 5.4.
dofile('patterns.lua')
for _,mode in ipairs(SaspModes) do
    local lit=0
    for t=0,3599 do
        for _,side in ipairs({-1,1}) do
            local mask,f,r,p=SaspPhase(mode,t,side)
            assert(mask>=0 and mask<=31 and p>=0 and p<=1)
            if mode=='rear' then assert(mask==0 and not f) end
            if mode=='scene' then assert(mask==31 and not f) end
            if mask~=0 or f or r then lit=lit+1 end
        end
    end
    assert((lit==0)==(mode=='off'))
end
local commands,events,threads={},{},{}
function RegisterCommand(n,f) commands[n]=f end
function RegisterNetEvent(n,f) events[n]=f end
function CreateThread(f) threads[#threads+1]=coroutine.create(f) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler() end
function AddTextEntry() end
function RegisterKeyMapping() end
function GetResourceKvpInt() return 0 end
function SetResourceKvpInt() end
function BeginTextCommandThefeedPost() end
function AddTextComponentSubstringPlayerName() end
function EndTextCommandThefeedPostTicker() end
function joaat() return 123 end
local now,driver,hash,lights,draws=0,5,123,true,0
source=42
function GetGameTimer() return now end
function GetNetworkTimeAccurate() return now end
function GetPlayerPed() return 5 end
PlayerPedId=GetPlayerPed
function GetVehiclePedIsIn() return 8 end
function DoesEntityExist() return true end
function GetEntityModel() return hash end
function GetPedInVehicleSeat() return driver end
local car={state={set=function(self,key,val,sync) assert(sync) self[key]=val end}}
function Entity() return car end
function TriggerClientEvent() end
function TriggerServerEvent(n,m) events[n](m) end
function GetGamePool() return {8} end
function GetEntityCoords() return setmetatable({},{__sub=function() return {} end}) end
function GetOffsetFromEntityInWorldCoords() return {x=0,y=0,z=0} end
function IsVehicleSirenOn() return lights end
function DrawMarker() draws=draws+1 end
function DrawLightWithRange() end
dofile('registry.lua')
dofile('client.lua')
local set=events['agc_sasp:setPattern']
set('invalid');assert(car.state[SaspKey]==nil)
driver=6;set('rear');assert(car.state[SaspKey]==nil)
now=400;driver=5;hash=1;set('rear');assert(car.state[SaspKey]==nil)
now=800;hash=123;commands.suppattern(nil,{});assert(car.state[SaspKey]=='pursuit')
set('off');assert(car.state[SaspKey]=='pursuit')
local function frame()
    draws=0
    for _,co in ipairs(threads) do assert(coroutine.resume(co)) end
    return draws
end
assert(frame()>0)
lights=false;assert(frame()==0)
lights=true;now=1200;set('rear');assert(frame()==1)
commands.supvisuals();assert(frame()==0)
commands.supvisuals();now=1600;set('off');assert(frame()==0)
print('Pattern, permission, rate limit, siren and visibility tests passed')
