

if CLIENT then
    local tomeequip = false
    local initiate_spell = false
    local cooldown = false
    local uniquecast = false

    Hook.Add("think", "getinput", function ()
        if Character.Controlled == nil then return end
        for affliction in Character.Controlled.CharacterHealth.GetAllAfflictions() do
            if affliction.Prefab.Identifier == 'mindfog' then
                for _, characters in pairs(Character.CharacterList) do
                    if characters.Name ~= Character.Controlled.Name then
                        characters.InvisibleTimer = 1
                    end
                end
            end
        end
        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand) == nil then return end

        local item = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand).Name

        if item == 'Magic Tome' and PlayerInput.SecondaryMouseButtonHeld() then
            if tomeequip == false then
                local message = Networking.Start("spellcast")
                message.WriteString("EQUIP")
                Networking.Send(message)
                tomeequip = true
                print('equip')
            end

            if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then 
                if cooldown == true and PlayerInput.PrimaryMouseButtonHeld() == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("COOLDOWN")
                    Networking.Send(message)
                    cooldown = false
                    uniquecast = false
                else
                    return 
                end
            end

            local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name

            if PlayerInput.PrimaryMouseButtonHeld() and PlayerInput.SecondaryMouseButtonHeld() and item2 == 'Casting Hand' then
                if initiate_spell == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("INITIAL")
                    Networking.Send(message)
                end
                initiate_spell = true
                if PlayerInput.KeyHit(Keys.W) then
                    local message = Networking.Start("spellcast")
                    message.WriteString("N")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.A) then
                    local message = Networking.Start("spellcast")
                    message.WriteString("W")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.S) then
                    local message = Networking.Start("spellcast")
                    message.WriteString("S")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.D) then
                    local message = Networking.Start("spellcast")
                    message.WriteString("E")
                    Networking.Send(message)
                end
            elseif initiate_spell == true then
                Timer.Wait(castspell, 100)
                initiate_spell = false
            elseif item2 == 'Backfire' or item2 == 'Ignis' or item2 == 'Sagitta' or item2 == 'Trickstus' then
                cooldown = true
            end

            if item2 == 'Trickstus' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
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
                local finalmessage = 'Trickstus,' .. closestchar
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                print(finalmessage)
                uniquecast = true
            end
        elseif tomeequip == true then
            local message = Networking.Start("spellcast")
            message.WriteString("UNEQUIP")
            Networking.Send(message)
            print('unequip')
            tomeequip = false
        end

        function castspell()
            local message = Networking.Start("spellcast")
            message.WriteString("CAST")
            Networking.Send(message)
        end

    end)
end

if SERVER then
    local upcastPrefab = AfflictionPrefab.Prefabs["upcast"]
    local downcastPrefab = AfflictionPrefab.Prefabs["downcast"]
    local leftcastPrefab = AfflictionPrefab.Prefabs["leftcast"]
    local rightcastPrefab = AfflictionPrefab.Prefabs["rightcast"]
    local spellcastingPrefab = AfflictionPrefab.Prefabs["spellcasting"]

    local ignisPrefab = ItemPrefab.GetItemPrefab("ignis")
    local sagittaPrefab = ItemPrefab.GetItemPrefab("sagitta")
    local sagittaspearPrefab = ItemPrefab.GetItemPrefab("sagittaspear")
    local trickstusPrefab = ItemPrefab.GetItemPrefab("trickstus")
    local trickstusafflictionPrefab = AfflictionPrefab.Prefabs["mindfog"]

    local startPrefab = ItemPrefab.GetItemPrefab("castinghand")
    local failedPrefab = ItemPrefab.GetItemPrefab("failedcast")

    local recievedspell = ''
    local spells = {
        EESEE = "Ignis",
        ENESS = "Sagitta",
        ESEN = "Trickstus",
    }

    local magicians = {}
    local newmagecast = true

    for key, value in pairs(spells) do
        print(key, value)
    end 

    local successfulcast = false

    Networking.Receive("spellcast", function(message, client)
        newmagecast = true
        local recieved = message.ReadString()
        local character = client.Character
        if recieved ~= 'CAST' and recieved ~= 'INITIAL' and recieved ~= 'COOLDOWN' and recieved ~= 'EQUIP' and recieved ~= 'UNEQUIP' then
            for key, value in pairs(magicians) do
                if key == character.Name then
                    magicians[key] = value .. recieved
                    newmagecast = false
                end
            end

            if newmagecast == true then
                magicians[character.Name] = recieved
            end

            if recieved == 'E' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), rightcastPrefab.Instantiate(0.1))
                print('right')
            elseif recieved == 'W' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), leftcastPrefab.Instantiate(0.1))
                print('left')
            elseif recieved == 'N' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), upcastPrefab.Instantiate(0.1))
                print('up')
            elseif recieved == 'S' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), downcastPrefab.Instantiate(0.1))
                print('down')
            end
        elseif recieved == 'CAST' then
            print('CAST: ' .. recievedspell)

            for key, value in pairs(magicians) do
                if key == character.Name then
                    recievedspell = value
                end
            end

            magicians[character.Name] = nil

            for key, value in pairs(spells) do
                if recievedspell == key then
                    print(value)
                    successfulcast = true
                    local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                    Entity.Spawner.AddEntityToRemoveQueue(castinghand)
                    castinghand.Remove()
                    character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(3))
                    if value == 'Ignis' then
                        Entity.Spawner.AddItemToSpawnQueue(ignisPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    elseif value == 'Sagitta' then
                        Entity.Spawner.AddItemToSpawnQueue(sagittaPrefab, character.Inventory, nil, nil, function(item)
                            Entity.Spawner.AddItemToSpawnQueue(sagittaspearPrefab, item.OwnInventory, nil, nil, function(item2)

                            end)
                            Entity.Spawner.AddItemToSpawnQueue(sagittaspearPrefab, item.OwnInventory, nil, nil, function(item2)

                            end)
                            Entity.Spawner.AddItemToSpawnQueue(sagittaspearPrefab, item.OwnInventory, nil, nil, function(item2)

                            end)
                        end)
                    elseif value == 'Trickstus' then
                        Entity.Spawner.AddItemToSpawnQueue(trickstusPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    end
                end
            end
            if successfulcast == false then
                local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                Entity.Spawner.AddEntityToRemoveQueue(castinghand)
                castinghand.Remove()
                
                Entity.Spawner.AddItemToSpawnQueue(failedPrefab, character.Inventory, nil, nil, function(item)

                end)
            end
            successfulcast = false
            recievedspell = ''
        elseif recieved == 'COOLDOWN' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

            end)
        elseif recieved == 'EQUIP' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

            end)
        elseif recieved == 'UNEQUIP' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
            Entity.Spawner.AddEntityToRemoveQueue(castinghand)
            castinghand.Remove()
        end
    end)

    Networking.Receive("spelleffect", function(message, client)
        local recieved = message.ReadString()
        local target = ''
        local spell = ''
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                spell = value
                print('1')
            elseif index == 2 then
                for _, characters in pairs(Character.CharacterList) do
                    if characters.Name == value then
                        target = characters
                        print('2')
                    end
                end
            end
        end

        print(spell)
        print(target)

        if spell == 'Trickstus' then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(20))
        end

    end)
end