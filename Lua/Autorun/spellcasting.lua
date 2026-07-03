

if CLIENT then
    local tomeequip = false
    local initiate_spell = false
    local cooldown = false
    local uniquecast = false
    local shieldtoggle = false

    local frame = GUI.Frame(GUI.RectTransform(Vector2(1, 1)), nil)
    frame.CanBeFocused = false

    local menu = GUI.Frame(GUI.RectTransform(Vector2(0.62, 0.9), frame.RectTransform, GUI.Anchor.TopLeft), nil)
    menu.CanBeFocused = false
    menu.Visible = false
    menu.RectTransform.AbsoluteOffset = Point(5, 37)

    local menuContent = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.45), menu.RectTransform, GUI.Anchor.TopLeft))
    menuContent.CanBeFocused = false
    menuContent.RectTransform.AbsoluteOffset = Point(5, 37)
    local menuList = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent.RectTransform, GUI.Anchor.BottomCenter))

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
                menu.Visible = not menu.Visible
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)

                Hook.Patch("Barotrauma.SubEditorScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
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

                if PlayerInput.KeyDown(Keys.Q) and shieldtoggle == false then
                    print('shield on')
                    local message = Networking.Start("spellcast")
                    message.WriteString("SHIELD_ON")
                    Networking.Send(message)
                    shieldtoggle = true
                elseif PlayerInput.KeyDown(Keys.Q) == false and shieldtoggle == true then
                    print('shield off')
                    local message = Networking.Start("spellcast")
                    message.WriteString("SHIELD_OFF")
                    Networking.Send(message)
                    shieldtoggle = false

                elseif PlayerInput.KeyHit(Keys.W) and shieldtoggle == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("N")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.A) and shieldtoggle == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("W")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.S) and shieldtoggle == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("S")
                    Networking.Send(message)
                elseif PlayerInput.KeyHit(Keys.D) and shieldtoggle == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("E")
                    Networking.Send(message)
                end
            elseif initiate_spell == true then
                Timer.Wait(castspell, 100)
                initiate_spell = false
            elseif item2 == 'Backfire' or item2 == 'Ignis' or item2 == 'Sagitta' or item2 == 'Trickstus' or item2 == 'Restituo' or item2 == 'Memento' or item2 == 'Armis' or item2 == 'Telorum' or item2 == 'Percutiens' then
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
            if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
            local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
            if item2 ~= 'Memento' then
                local message = Networking.Start("spellcast")
                message.WriteString("UNEQUIP")
                Networking.Send(message)
                print('unequip')
            end
            menu.Visible = not menu.Visible
            tomeequip = false
            Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                frame.AddToGUIUpdateList()
            end)

            Hook.Patch("Barotrauma.SubEditorScreen", "AddToGUIUpdateList", function()
                frame.AddToGUIUpdateList()
            end)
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
    local manashieldPrefab = AfflictionPrefab.Prefabs["manashield"]

    local ignisPrefab = ItemPrefab.GetItemPrefab("ignis")
    local sagittaPrefab = ItemPrefab.GetItemPrefab("sagitta")
    local sagittaspearPrefab = ItemPrefab.GetItemPrefab("sagittaspear")
    local trickstusPrefab = ItemPrefab.GetItemPrefab("trickstus")
    local trickstusafflictionPrefab = AfflictionPrefab.Prefabs["mindfog"]
    local restituoPrefab = ItemPrefab.GetItemPrefab("restituo")
    local mementoPrefab = ItemPrefab.GetItemPrefab("memento")
    local armisPrefab = ItemPrefab.GetItemPrefab("armis")
    local armisballPrefab = ItemPrefab.GetItemPrefab("armisball")
    local telorumPrefab = ItemPrefab.GetItemPrefab("telorum")

    local percutiensPrefab = ItemPrefab.GetItemPrefab("percutiens")

    local startPrefab = ItemPrefab.GetItemPrefab("castinghand")
    local failedPrefab = ItemPrefab.GetItemPrefab("failedcast")

    local neurotraumaPrefab = AfflictionPrefab.Prefabs["cerebralhypoxia"]
    local internalbleedingPrefab = AfflictionPrefab.Prefabs["internalbleeding"]
    local internaldamagePrefab = AfflictionPrefab.Prefabs["internaldamage"]
    local bleedingPrefab = AfflictionPrefab.Prefabs["bleeding"]
    local tempobreakPrefab = AfflictionPrefab.Prefabs["tempobreak"]

    local recievedspell = ''
    
    local spells = {
        EESEE = "Ignis",
        ENESS = "Sagitta",
        ESENNWNE = "Trickstus",
        ENEENW = "Restituo",
        ESE = "Armis",
        ENESSWSE = "Telorum",
        EESWSEENN = "Memento",

        NENWWSWNNE = "Percutiens",
    }

    for key, value in pairs(spells) do
        print(key, value)
    end 

    local magicians = {}
    local newmagecast = true
    local memories = {}
    local tempo = {}
    local tempoticks = 0
    local shieldticks = 0

    local successfulcast = false

    Networking.Receive("spellcast", function(message, client)
        newmagecast = true
        local recieved = message.ReadString()
        local character = client.Character
        if recieved ~= 'CAST' and recieved ~= 'INITIAL' and recieved ~= 'COOLDOWN' and recieved ~= 'EQUIP' and recieved ~= 'UNEQUIP' and recieved ~= 'SHIELD_ON' and recieved ~= 'SHIELD_OFF' then
            for key, value in pairs(magicians) do
                if key == character.Name then
                    magicians[key] = value .. recieved
                    newmagecast = false
                end
            end

            if newmagecast == true then
                magicians[character.Name] = recieved
            end

            for key, value in pairs(tempo) do
                if key == character.Name then
                    tempo[key] = value + 3
                    newmagecast = false
                    if tempo[key] >= 100 then
                        print('brain damage')
                        tempo[key] = 70
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                    end
                end
            end

            if newmagecast == true then
                tempo[character.Name] = 3
            end

            print(tempo[character.Name])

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
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))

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
                    elseif value == 'Restituo' then
                        Entity.Spawner.AddItemToSpawnQueue(restituoPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    elseif value == 'Telorum' then
                        Entity.Spawner.AddItemToSpawnQueue(telorumPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    elseif value == 'Percutiens' then
                        Entity.Spawner.AddItemToSpawnQueue(percutiensPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    elseif value == 'Armis' then
                        Entity.Spawner.AddItemToSpawnQueue(armisPrefab, character.Inventory, nil, nil, function(item)
                            Entity.Spawner.AddItemToSpawnQueue(armisballPrefab, item.OwnInventory, nil, nil, function(item2)

                            end)
                        end)
                    elseif value == 'Memento' then
                        Entity.Spawner.AddItemToSpawnQueue(mementoPrefab, character.Inventory, nil, nil, function(item)
                            local retrieved = {}
                            local retreivedmemories = ''

                            for key, value in pairs(memories) do
                                if key == character.Name then
                                    retreivedmemories = value
                                end
                            end

                            for item in string.gmatch(retreivedmemories, "([^,]+)") do
                                table.insert(retrieved, item)
                            end

                            for index, value in ipairs(retrieved) do
                                print(value)
                                Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(value), item.OwnInventory, nil, nil, function(item2)

                                end)
                            end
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
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

            end)
        elseif recieved == 'EQUIP' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

            end)
        elseif recieved == 'UNEQUIP' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
            local castinghand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
            Entity.Spawner.AddEntityToRemoveQueue(castinghand)
            castinghand.Remove()
        elseif recieved == 'SHIELD_ON' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(1))
        elseif recieved == 'SHIELD_OFF' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
        end
    end)

    for _, characters in pairs(Character.CharacterList) do
        for affliction in characters.CharacterHealth.GetAllAfflictions() do
            if affliction.Prefab.Identifier == 'mindfog' then
                characters.AIController.objectiveManager.CurrentObjective.Abandon = true
            end
        end
    end

    Hook.Add("think", "getinput", function ()
        for _, characters in pairs(Character.CharacterList) do
            if characters.IsBot == true then
                for affliction in characters.CharacterHealth.GetAllAfflictions() do
                    if affliction.Prefab.Identifier == 'mindfog' then
                        characters.AIController.objectiveManager.CurrentObjective.Abandon = true
                    end
                end
            end
        end
    end)

    Hook.Add("think", "manashieldtempo", function ()
        shieldticks = shieldticks + 1
        if shieldticks < 20 then return end
        shieldticks = 0

        for _, characters in pairs(Character.CharacterList) do
            for affliction in characters.CharacterHealth.GetAllAfflictions() do
                if affliction.Prefab.Identifier == 'manashield' then
                    print(tempo[characters.Name])
                    tempo[characters.Name] = tempo[characters.Name] + 5
                    if tempo[characters.Name] >= 100 then
                        print('brain damage')
                        tempo[characters.Name] = 70
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                    end
                end
            end
        end
    end)

    Hook.Add("think", "tempodecay", function ()
        tempoticks = tempoticks + 1
        if tempoticks < 60 then return end
        tempoticks = 0

        for key, value in pairs(tempo) do
            if tempo[key] > 0 then
                tempo[key] = value - 1
                print(tempo[key])
            end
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
            elseif index == 2 then
                for _, characters in pairs(Character.CharacterList) do
                    if characters.Name == value then
                        target = characters
                    end
                end
            end
        end

        print(spell)
        print(target)

        if spell == 'Trickstus' then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(10))
            target.AIController.objectiveManager.CurrentObjective.Abandon = true
        end

    end)

    Hook.Add("mementostorage", function(effect, deltaTime, item, targets, worldPosition, element)
        local caster = item.ParentInventory.Owner
        
        memories[caster.Name] = nil

        local finalstring = ''

        for item in item.OwnInventory.GetAllItems(false) do
            local stored = item.Prefab.Identifier
            print(stored)

            finalstring = finalstring .. tostring(stored) .. ","
        end

        memories[caster.Name] = finalstring

        for key, value in pairs(memories) do
            if key == caster.Name then
                print(key .. ": " .. value)
            end
        end
    end)
end