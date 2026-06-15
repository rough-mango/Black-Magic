

if CLIENT then
    local tomeequip = false
    local initiate_spell = false
    local cooldown = false

    Hook.Add("think", "getinput", function ()
        if Character.Controlled == nil then return end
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
            elseif item2 == 'Backfire' or item2 == 'Ignis' then
                cooldown = true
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
    local castingsoundPrefab = AfflictionPrefab.Prefabs["castingsound"]

    local ignisPrefab = ItemPrefab.GetItemPrefab("ignis")

    local startPrefab = ItemPrefab.GetItemPrefab("castinghand")
    local failedPrefab = ItemPrefab.GetItemPrefab("failedcast")

    local recievedspell = ''
    local spells = {
        EESEE = "Ignis",
        ENESS = "Sagitta",
    }

    for key, value in pairs(spells) do
        print(key, value)
    end 

    local successfulcast = false

    Networking.Receive("spellcast", function(message, client)
        local recieved = message.ReadString()
        local character = client.Character
        if recieved ~= 'CAST' and recieved ~= 'INITIAL' and recieved ~= 'COOLDOWN' and recieved ~= 'EQUIP' and recieved ~= 'UNEQUIP' then
            recievedspell = recievedspell .. recieved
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
            for key, value in pairs(spells) do
                if recievedspell == key then
                    print(value)
                    successfulcast = true
                    local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                    Entity.Spawner.AddEntityToRemoveQueue(castinghand)
                    castinghand.Remove()
                    character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), castingsoundPrefab.Instantiate(1))
                    if value == 'Ignis' then
                        Entity.Spawner.AddItemToSpawnQueue(ignisPrefab, character.Inventory, nil, nil, function(item)
                            local handslot = character.Inventory.FindLimbSlot(InvSlotType.RightHand)
                            character.Inventory.ForceToSlot(item, handslot)
                        end)
                    end
                end
            end
            if successfulcast == false then
                local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                Entity.Spawner.AddEntityToRemoveQueue(castinghand)
                castinghand.Remove()
                
                Entity.Spawner.AddItemToSpawnQueue(failedPrefab, character.Inventory, nil, nil, function(item)
                local handslot = character.Inventory.FindLimbSlot(InvSlotType.RightHand)
                character.Inventory.ForceToSlot(item, handslot)
                end)
            end
            successfulcast = false
            recievedspell = ''
        elseif recieved == 'COOLDOWN' then
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)
            local handslot = character.Inventory.FindLimbSlot(InvSlotType.RightHand)
            character.Inventory.ForceToSlot(item, handslot)
            end)
        elseif recieved == 'EQUIP' then
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)
            local handslot = character.Inventory.FindLimbSlot(InvSlotType.RightHand)
            character.Inventory.ForceToSlot(item, handslot)
            end)
        elseif recieved == 'UNEQUIP' then
            local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
            Entity.Spawner.AddEntityToRemoveQueue(castinghand)
            castinghand.Remove()
        end
    end)
end