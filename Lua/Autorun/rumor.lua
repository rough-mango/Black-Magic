local rumoractive = false
local content = ''
local cooldown = false

if CLIENT then

    Hook.Add("think", "The-Rumor", function ()
        if Character.Controlled == nil then return end

        local hasmaterial = false

        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.HealthInterface) ~= nil then
            local splicer = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.HealthInterface)
            if splicer.OwnInventory ~= nil then
                for gene in splicer.OwnInventory.GetAllItems(false) do
                    if gene.Prefab.Identifier == 'verity_geneticmaterial' then
                        hasmaterial = true
                    end
                end
                if hasmaterial == true then
                    if PlayerInput.KeyDown(Keys.LeftAlt) and PlayerInput.KeyHit(Keys.E) and rumoractive == false then
                        local closestchar = ''
                        local closestdist = 2
                        for _, characters in pairs(Character.CharacterList) do
                            if characters.Name ~= Character.Controlled.Name and characters.CanHearCharacter(Character.Controlled) and characters.IsDead == false then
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
                        if closestchar ~= '' then
                            print('rumor')
                            local message = Networking.Start("rumorer")
                            message.WriteString(Character.Controlled.Name)
                            Networking.Send(message)

                            local message = Networking.Start("rumorenchant")
                            message.WriteString(closestchar)
                            Networking.Send(message)
                            rumoractive = true
                        end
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

                    Networking.Receive("timeout", function(message)
                        local cleanmessage = message.ReadString()
                        rumoractive = false
                    end)
                end
            end
        end

    end)

    Hook.Add("chatMessage", "followup", function (message, sender)
        if rumoractive == true then
            if sender.Character == nil then return end
            if sender.Character == Character.Controlled then
                local lowercasemessage = string.lower(message)
                if lowercasemessage == "felt hot" then
                    local message = Networking.Start("rumoractive")
                    message.WriteString("hot")
                    Networking.Send(message)
                    rumoractive = false
                elseif lowercasemessage == "felt sick" then
                    local message = Networking.Start("rumoractive")
                    message.WriteString("sick")
                    Networking.Send(message)
                    rumoractive = false
                elseif lowercasemessage == "were flung away" then
                    local message = Networking.Start("rumoractive")
                    message.WriteString("flung")
                    Networking.Send(message)
                    rumoractive = false
                elseif lowercasemessage == "fell asleep" then
                    local message = Networking.Start("rumoractive")
                    message.WriteString("asleep")
                    Networking.Send(message)
                    rumoractive = false
                elseif lowercasemessage == "went mad" then
                    local message = Networking.Start("rumoractive")
                    message.WriteString("mad")
                    Networking.Send(message)
                    rumoractive = false
                end
            end
        end
    end)

end

if SERVER then

    local rumorPrefab = AfflictionPrefab.Prefabs["rumorenchant"]
    local cooldownPrefab = AfflictionPrefab.Prefabs["rumorcooldown"]
    local lungdamagePrefab = AfflictionPrefab.Prefabs["lungdamage"]
    local bloodvomitPrefab = AfflictionPrefab.Prefabs["sym_hematemesis"]

    local stunPrefab = AfflictionPrefab.Prefabs["stun"]
    local shockPrefab = AfflictionPrefab.Prefabs["electricshock"]
    local burningPrefab = AfflictionPrefab.Prefabs["burning"]
    local nauseaPrefab = AfflictionPrefab.Prefabs["nausea"]

    local target = ''
    local rumorer = ''
    local timer = 0

    Networking.Receive("rumorer", function(message, client)
        local recieved = message.ReadString()
        for _, users in pairs(Character.CharacterList) do
            if users.Name == recieved then
                rumorer = users
            end
        end
        rumorer.Speak("I heard a rumor that you...", ChatMessageType.Default)
        if rumorer.CharacterHealth.GetAfflictionStrength('slow', 'rumorcooldown', true) > 0 then
            rumorer.CharacterHealth.ApplyAffliction(rumorer.AnimController.GetLimb(LimbType.Head), cooldownPrefab.Instantiate(30))
            rumorer.CharacterHealth.ApplyAffliction(rumorer.AnimController.GetLimb(LimbType.Torso), lungdamagePrefab.Instantiate(51))
        else
            rumorer.CharacterHealth.ApplyAffliction(rumorer.AnimController.GetLimb(LimbType.Head), cooldownPrefab.Instantiate(15))
        end
    end)

    Hook.Add("think", "The-Rumor", function ()
        if target ~= '' then
            timer = timer + 1
            if timer == 400 then
                timer = 0
                target = ''
                rumoractive = false
                for key, client in pairs(Client.ClientList) do
                    local message = Networking.Start("timeout")
                    message.WriteString("timeout")
                    Networking.Send(message, client.Connection)
                end
                print('timeout')
            end
        else
            timer = 0
        end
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
        for _, characters in pairs(Character.CharacterList) do
            if characters.Name == target then
                characters.CharacterHealth.ReduceAfflictionOnAllLimbs('rumorenchant', 999)
                characters.CharacterHealth.ReduceAfflictionOnAllLimbs('electricshock', 999)
                if message == 'hot' then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.LeftArm), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.RightArm), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.LeftLeg), burningPrefab.Instantiate(50))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.RightLeg), burningPrefab.Instantiate(50))

                elseif message == 'sick' then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), nauseaPrefab.Instantiate(100))
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), sickeningPrefab.Instantiate(50))

                elseif message == 'asleep' then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(50))

                elseif message == 'flung' then
                    local rumorerposition = rumorer.WorldPosition
                    local targetposition = characters.WorldPosition
                    local direction = Vector2.Normalize(rumorerposition - targetposition)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(5))
                    characters.AnimController.MainLimb.body.ApplyForce(-direction * 20000)

                elseif message == 'mad' then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), AfflictionPrefab.Prefabs["psychosis"].Instantiate(100))
                end
            end
        end
        target = ''
    end)
end