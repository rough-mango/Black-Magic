local rumoractive = false
local content = ''

if CLIENT then

    Hook.Add("think", "check-file", function ()
        local f = assert(io.open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\INCOMING.txt', "rb"))
        content = f:read("*all")
        f:close()
    end)

    Hook.Add("think", "The-Rumor", function ()

        if string.find(content, "rumor") and rumoractive == false then
            print('rumor')
            local closestchar = ''
            local closestdist = 2
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name ~= Character.Controlled.Name and characters.CanHearCharacter(Character.Controlled) then
                    local targetcharaposX = characters.WorldPosition.X
                    local targetcharaposY = characters.WorldPosition.Y
                    local controlledcursorposX = Character.Controlled.CursorWorldPosition.X
                    local controlledcursorposY = Character.Controlled.CursorWorldPosition.Y
                    local distance = math.floor(math.sqrt((targetcharaposX - controlledcursorposX)^2 + (targetcharaposY - controlledcursorposY)^2)/100)
                    if distance < closestdist then
                        closestdist = distance
                        closestchar = characters.Name
                    end
                end
            end
            local message = Networking.Start("rumorer")
            message.WriteString(Character.Controlled.Name)
            Networking.Send(message)

            local message = Networking.Start("rumorenchant")
            message.WriteString(closestchar)
            Networking.Send(message)
            rumoractive = true
        end

        if string.find(content, "hot") and rumoractive == true then
            local message = Networking.Start("rumoractive")
            message.WriteString("hot")
            Networking.Send(message)
            rumoractive = false
        elseif string.find(content, "sick") and rumoractive == true then
            local message = Networking.Start("rumoractive")
            message.WriteString("sick")
            Networking.Send(message)
            rumoractive = false
        elseif string.find(content, "flung") and rumoractive == true then
            local message = Networking.Start("rumoractive")
            message.WriteString("flung")
            Networking.Send(message)
            rumoractive = false
        elseif string.find(content, "asleep") and rumoractive == true then
            local message = Networking.Start("rumoractive")
            message.WriteString("asleep")
            Networking.Send(message)
            rumoractive = false
        elseif string.find(content, "mad") and rumoractive == true then
            local message = Networking.Start("rumoractive")
            message.WriteString("mad")
            Networking.Send(message)
            rumoractive = false
        end
    end)

end

if SERVER then

    local rumorPrefab = AfflictionPrefab.Prefabs["rumorenchant"]
    local stunPrefab = AfflictionPrefab.Prefabs["stun"]
    local shockPrefab = AfflictionPrefab.Prefabs["electricshock"]
    local burningPrefab = AfflictionPrefab.Prefabs["burning"]
    local nauseaPrefab = AfflictionPrefab.Prefabs["nausea"]
    local sickeningPrefab = AfflictionPrefab.Prefabs["LCnauseating"]
    local confusionPrefab = AfflictionPrefab.Prefabs["LCinvertcontrols"]
    local psychosislist = {"psychosis", "LCdistortionworst", "LCBloodWritingActive", "LCdarkvision", "LCblotches", "LCUnsteadyhands", "LCZoophobia", "LCBloodWriting", "LCmemorylossheavy", "LCfeebled", "LCLightSwitch", "LCmomentaryblackouts", "LCImaginaryItems"}

    local target = ''
    local user = ''
    
    Networking.Receive("rumorer", function(message, client)
        user = message.ReadString()
    end)

    Networking.Receive("rumorenchant", function(message, client)
        target = message.ReadString()
        for _, characters in pairs(Character.CharacterList) do
            if characters.Name == target then
                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), rumorPrefab.Instantiate(8))
            end
        end
    end)

    Networking.Receive("rumoractive", function(message, client)
        message = message.ReadString()
        print(target)
        print(message)
        if message == 'hot' then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == target then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.LeftArm), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.RightArm), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.LeftLeg), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.RightLeg), burningPrefab.Instantiate(50))
                end
            end
        elseif message == 'sick' then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == target then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), nauseaPrefab.Instantiate(100))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), sickeningPrefab.Instantiate(50))
                end
            end
        elseif message == 'asleep' then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == target then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(50))
                end
            end
        elseif message == 'flung' then
            for _, targets in pairs(Character.CharacterList) do
                if targets.Name == target then
                    for _, users in pairs(Character.CharacterList) do
                        if users.Name == user then
                            local userposition = users.WorldPosition
                            local targetposition = targets.WorldPosition
                            local direction = Vector2.Normalize(userposition - targetposition)
                            targets.CharacterHealth.ApplyAffliction(targets.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(5))
                            targets.AnimController.MainLimb.body.ApplyForce(-direction * 20000)
                        end
                    end
                end
            end
        elseif message == 'mad' then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == target then
                    for index, item in ipairs(psychosislist) do
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), AfflictionPrefab.Prefabs[item].Instantiate(100))
                    end
                end
            end
        end
        target = ''
    end)
end