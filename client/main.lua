local isRCActive = false
local rcVehicle = nil
local rcCam = nil
local isCamOnCar = false
local controllerProp = nil

local torque = Config.torque
local steeringSmoothness = Config.steeringSmoothness
local maxSteeringAngle = Config.maxSteeringAngle
local jumpForce = Config.jumpForce
local maxSpeedKmh = Config.maxSpeed

local animDict = "amb@world_human_stand_mobile@male@text@base"
local animName = "base"
local propModel = `prop_controller_01`

RegisterNetEvent('old_rcBandito:startRC')
AddEventHandler('old_rcBandito:startRC', function()
    if isRCActive then return end

    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed)


    RequestModel(`rcbandito`)
    RequestModel(propModel)
    RequestAnimDict(animDict)
    RequestAnimDict('random@domestic')

    while not HasModelLoaded(`rcbandito`) or not HasModelLoaded(propModel) or not HasAnimDictLoaded(animDict) or not HasAnimDictLoaded('random@domestic') do
        Wait(10)
    end

    TaskPlayAnim(playerPed, 'random@domestic', 'pickup_low', 8.0, -8.0, 1200, 0, 0, false, false, false)
    Wait(1000)

    local spawnCoords = coords + (forward * 1.5)

    ESX.Game.SpawnVehicle('rcbandito', spawnCoords, GetEntityHeading(playerPed), function(vehicle)
        rcVehicle = vehicle
        isRCActive = true

        SetVehicleNumberPlateText(vehicle, "REMOTE")
        SetEntityAsMissionEntity(vehicle, true, true)
        SetVehicleDoorsLocked(vehicle, 2)
        SetVehicleEngineOn(vehicle, true, true, false)
        SetVehicleOnGroundProperly(vehicle)
        ActivatePhysics(vehicle)
        SetEntityRecordsCollisions(vehicle, true)


        controllerProp = CreateObject(propModel, coords.x, coords.y, coords.z, true, true, true)

        AttachEntityToEntity(controllerProp, playerPed, GetPedBoneIndex(playerPed, 28422),
            0.0, 0.0, -0.04,
            0.0, 0.0, 0.0,
            true, true, false, true, 1, true
        )


        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)

        local currentSteering = 0.0

        CreateThread(function()
            while isRCActive do
                Wait(0)


                DisableControlAction(0, 22, true)
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 257, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 142, true)


                if not DoesEntityExist(rcVehicle) then
                    StopRC(false)
                    break
                end


                if not IsEntityPlayingAnim(playerPed, animDict, animName, 3) then
                    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)
                end


                local dist = #(GetEntityCoords(playerPed) - GetEntityCoords(rcVehicle))


                local r, g, b = 0, 255, 0

                if dist > 50.0 then
                    r, g, b = 150, 150, 150
                    ESX.ShowHelpNotification("~r~SIGNAL PERDU ! RAPPROCHEZ-VOUS")
                else
                    if dist > 40.0 then
                        r, g, b = 255, 0, 0
                    elseif dist > 20.0 then
                        r, g, b = 255, 165, 0
                    end

                    ESX.ShowHelpNotification(
                        "Conduire: ~INPUT_CELLPHONE_UP~ ~INPUT_CELLPHONE_DOWN~ ~INPUT_CELLPHONE_LEFT~ ~INPUT_CELLPHONE_RIGHT~\nSaut: ~INPUT_JUMP~\nCaméra: ~INPUT_LOOK_BEHIND~\nRamasser: ~INPUT_VEH_DUCK~")
                end


                if DoesEntityExist(controllerProp) then
                    local propCoords = GetEntityCoords(controllerProp)
                    local carCoords = GetEntityCoords(rcVehicle)
                    DrawLine(propCoords.x, propCoords.y, propCoords.z, carCoords.x, carCoords.y, carCoords.z + 0.3, r, g,
                        b, 150)
                end


                if not NetworkHasControlOfEntity(rcVehicle) then
                    NetworkRequestControlOfEntity(rcVehicle)
                end

                if dist <= 50.0 then
                    if IsDisabledControlJustPressed(0, 22) then
                        if IsVehicleOnAllWheels(rcVehicle) then
                            ApplyForceToEntity(rcVehicle, 1, 0.0, 0.0, jumpForce, 0.0, 0.0, 0.0, 0, true, true, true,
                                false, true)
                        end
                    end


                    local currentForce = 0.0
                    local currentSpeedKmh = GetEntitySpeed(rcVehicle) * 3.6
                    if IsControlPressed(0, 172) then
                        if currentSpeedKmh < maxSpeedKmh then
                            currentForce = torque
                        end
                    elseif IsControlPressed(0, 173) then
                        if currentSpeedKmh < maxSpeedKmh then
                            currentForce = -torque
                        end
                    end

                    if currentForce ~= 0.0 then
                        ApplyForceToEntity(rcVehicle, 1, 0.0, currentForce, 0.0, 0.0, 0.0, 0.0, 0, true, true, true,
                            false, true)
                    end


                    local targetSteering = 0.0
                    if IsControlPressed(0, 174) then
                        targetSteering = maxSteeringAngle
                    elseif IsControlPressed(0, 175) then
                        targetSteering = -maxSteeringAngle
                    end

                    if currentSteering < targetSteering then
                        currentSteering = currentSteering + steeringSmoothness
                        if currentSteering > targetSteering then currentSteering = targetSteering end
                    elseif currentSteering > targetSteering then
                        currentSteering = currentSteering - steeringSmoothness
                        if currentSteering < targetSteering then currentSteering = targetSteering end
                    end

                    SetVehicleSteeringAngle(rcVehicle, currentSteering)
                end

                if IsControlJustPressed(0, 26) then ToggleCamera() end

                if IsControlJustPressed(0, 73) then
                    if dist <= 2.0 then
                        StopRC(true)
                    else
                        ESX.ShowNotification("Trop loin pour ramasser le véhicule !")
                    end
                end
            end
        end)
    end)
end)

function ToggleCamera()
    if not isCamOnCar then
        if not DoesCamExist(rcCam) then
            rcCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        end
        AttachCamToEntity(rcCam, rcVehicle, 0.0, -1.2, 0.6, true)
        SetCamRot(rcCam, GetEntityRotation(rcVehicle, 2), 2)
        SetCamActive(rcCam, true)
        RenderScriptCams(true, false, 500, true, true)
        isCamOnCar = true

        CreateThread(function()
            while isCamOnCar and isRCActive do
                Wait(0)
                local carRot = GetEntityRotation(rcVehicle, 2)
                SetCamRot(rcCam, carRot.x, carRot.y, carRot.z, 2)
            end
        end)
    else
        RenderScriptCams(false, false, 500, true, true)
        DestroyCam(rcCam, false)
        rcCam = nil
        isCamOnCar = false
    end
end

function StopRC(returnItem)
    local playerPed = PlayerPedId()
    isRCActive = false
    isCamOnCar = false

    RenderScriptCams(false, false, 0, true, true)
    if DoesCamExist(rcCam) then DestroyCam(rcCam, false) end

    if DoesEntityExist(rcVehicle) then
        DeleteEntity(rcVehicle)
    end
    rcVehicle = nil

    ClearPedTasks(playerPed)
    if DoesEntityExist(controllerProp) then
        DeleteEntity(controllerProp)
        controllerProp = nil
    end

    SetModelAsNoLongerNeeded(propModel)
    RemoveAnimDict(animDict)
    RemoveAnimDict('random@domestic')

    if returnItem then
        TriggerServerEvent('old_rcBandito:returnItem')
    else
        ESX.ShowNotification("RC Bandito détruit.")
    end
end
