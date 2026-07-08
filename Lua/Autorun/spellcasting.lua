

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

    local menu_tempo = GUI.Frame(GUI.RectTransform(Vector2(0.62, 0.2), frame.RectTransform, GUI.Anchor.BottomCenter), nil)
    menu_tempo.CanBeFocused = false
    menu_tempo.Visible = false
    menu_tempo.RectTransform.AbsoluteOffset = Point(0, 55)
    local menuContent_tempo = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.2), menu_tempo.RectTransform, GUI.Anchor.BottomCenter))
    menuContent_tempo.CanBeFocused = false
    menuContent_tempo.RectTransform.AbsoluteOffset = Point(0, 55)
    local menuList_tempo = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_tempo.RectTransform, GUI.Anchor.BottomCenter))
    local menuList_tempotext = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_tempo.RectTransform, GUI.Anchor.BottomCenter))
    local progressbar = GUI.ProgressBar(GUI.RectTransform(Vector2(0.995, 1), menuList_tempo.Content.RectTransform), 0, Color((255), (0), (0)), "GUIProgressBar", true)
    progressbar.CanBeFocused = false
    local textBox = GUI.TextBlock(GUI.RectTransform(Vector2(1, 1), menuList_tempotext.Content.RectTransform), "0/100", nil, GUI.Style.Font, GUI.Alignment.Center)
    textBox.TextColor = Color((255), (0), (0))
    textBox.CanBeFocused = false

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

        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand) == nil then 
            if tomeequip == true then
                if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
                local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
                if item2 ~= 'Memento' and item2 ~= 'Sanguine Restituo' then
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    print('unequip')
                elseif item2 == 'Sanguine Restituo' then
                    print('sent sanguine stop')
                    local finalmessage = 'Sanguine,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                end
                menu.Visible = not menu.Visible
                menu_tempo.Visible = not menu_tempo.Visible
                tomeequip = false
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
            else
                return 
            end
        end

        local item = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand).Name

        if item == 'Magic Tome' and PlayerInput.SecondaryMouseButtonHeld() and Character.Controlled.IsRagdolled == false and Character.Controlled.IsKnockedDown == false and Character.Controlled.IsUnconscious == false then

            if tomeequip == false then
                local message = Networking.Start("spellcast")
                message.WriteString("EQUIP")
                Networking.Send(message)
                tomeequip = true
                print('equip')
                menu.Visible = not menu.Visible
                menu_tempo.Visible = not menu_tempo.Visible
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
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

                if PlayerInput.KeyDown(Keys.F) and shieldtoggle == false then
                    print('shield on')
                    local message = Networking.Start("spellcast")
                    message.WriteString("SHIELD_ON")
                    Networking.Send(message)
                    shieldtoggle = true
                elseif PlayerInput.KeyDown(Keys.F) == false and shieldtoggle == true then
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
            elseif item2 == 'Backfire' or item2 == 'Ignis' or item2 == 'Sagitta' or item2 == 'Trickstus' or item2 == 'Restituo' or item2 == 'Memento' or item2 == 'Armis' or item2 == 'Telorum' or item2 == 'Percutiens' or item2 == 'Snarvindur' or item2 == 'Manus Dei' or item2 == 'Sanguine Restituo' then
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
            elseif item2 == 'Sanguine Restituo' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                print('sent sanguine start')
                local finalmessage = 'Sanguine,START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Sanguine Restituo' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
                    print('sent sanguine stop')
                    local finalmessage = 'Sanguine,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                end
            end
        elseif tomeequip == true then
            if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
            local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
            if item2 ~= 'Memento' and item2 ~= 'Sanguine Restituo' then
                local message = Networking.Start("spellcast")
                message.WriteString("UNEQUIP")
                Networking.Send(message)
                print('unequip')
            elseif item2 == 'Sanguine Restituo' then
                print('sent sanguine stop')
                local finalmessage = 'Sanguine,STOP'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                local message = Networking.Start("spellcast")
                message.WriteString("UNEQUIP")
                Networking.Send(message)
                uniquecast = false
            end
            menu.Visible = not menu.Visible
            menu_tempo.Visible = not menu_tempo.Visible
            tomeequip = false
            Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                frame.AddToGUIUpdateList()
            end)
        end

        function castspell()
            local message = Networking.Start("spellcast")
            message.WriteString("CAST")
            Networking.Send(message)
        end

    end)

    Networking.Receive("tempobarupdater", function(message)
        local cleanmessage = tonumber(message.ReadString())
        progressbar.BarSize = cleanmessage
        textBox.Text = tostring(math.floor(cleanmessage * 100)) .. "/100"

        Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
            frame.AddToGUIUpdateList()
        end)

        Hook.Patch("Barotrauma.SubEditorScreen", "AddToGUIUpdateList", function()
            frame.AddToGUIUpdateList()
        end)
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
    local snarvindurPrefab = ItemPrefab.GetItemPrefab("snarvindur")

    local percutiensPrefab = ItemPrefab.GetItemPrefab("percutiens")
    local manusdeiPrefab = ItemPrefab.GetItemPrefab("manusdei")
    local manusdeifireballPrefab = ItemPrefab.GetItemPrefab("manusdeifireball")
    local sanguinerestituoPrefab = ItemPrefab.GetItemPrefab("sanguinerestituo")
    local sanguineafflictionPrefab = AfflictionPrefab.Prefabs["sanguine"]

    local startPrefab = ItemPrefab.GetItemPrefab("castinghand")

    local basicspell_backfires = {
        "backfire_ignis",
        "backfire_sagitta",
        "backfire_trickstus",
        "backfire_armis",
        "backfire_telorum",
        "backfire_snarvindur"
    }

    local godspell_backfires = {
        "backfire_percutiens",
        "backfire_manusdei"
    }

    local neurotraumaPrefab = AfflictionPrefab.Prefabs["cerebralhypoxia"]
    local internalbleedingPrefab = AfflictionPrefab.Prefabs["internalbleeding"]
    local internaldamagePrefab = AfflictionPrefab.Prefabs["internaldamage"]
    local bleedingPrefab = AfflictionPrefab.Prefabs["bleeding"]
    local bloodlossPrefab = AfflictionPrefab.Prefabs["bloodloss"]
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
        ENEES = "Snarvindur",
        
        NENWWSWNNE = "Percutiens",
        NWNNESEENESS = "Manus Dei",
        NNWSWNNEEESENNENWWSS = "Sanguine Restituo",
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
    local updateclientticks = 0

    local sanguinecasters = {}
    local sanguineticks = 0
    local sanguinerepairs = {
        "junctionbox",
        "navterminal",
        "reactor1",
        "pump",
        "smallpump",
        "powerdistributor",
        "engine",
        "largeengine",
        "oxygenerator",
        "battery",
        "supercapacitor",
        "door",
        "windoweddoor",
        "hatch",
        "doorwbuttons",
        "windoweddoorwbuttons",
        "hatchwbuttons",
        "dockingport",
        "dockinghatch",
        "ductblock",
        "smalldoor",
        "sonarmonitor",
        "statusmonitor",
        "coilgunloader",
        "chaingunloader",
        "flakcannonloader",
        "pulselaserloader",
        "railgunloadersmall",
    }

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

            if recieved == 'E' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), rightcastPrefab.Instantiate(0.1))
            elseif recieved == 'W' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), leftcastPrefab.Instantiate(0.1))
            elseif recieved == 'N' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), upcastPrefab.Instantiate(0.1))
            elseif recieved == 'S' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), downcastPrefab.Instantiate(0.1))
            end
        elseif recieved == 'CAST' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))

            for key, value in pairs(magicians) do
                if key == character.Name then
                    recievedspell = value
                end
            end

            print('CAST: ' .. recievedspell)

            magicians[character.Name] = nil

            if recievedspell ~= '' then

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
                        elseif value == 'Snarvindur' then
                            Entity.Spawner.AddItemToSpawnQueue(snarvindurPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Armis' then
                            Entity.Spawner.AddItemToSpawnQueue(armisPrefab, character.Inventory, nil, nil, function(item)
                                Entity.Spawner.AddItemToSpawnQueue(armisballPrefab, item.OwnInventory, nil, nil, function(item2)

                                end)
                            end)
                        elseif value == 'Manus Dei' then
                            Entity.Spawner.AddItemToSpawnQueue(manusdeiPrefab, character.Inventory, nil, nil, function(item)
                                Entity.Spawner.AddItemToSpawnQueue(manusdeifireballPrefab, item.OwnInventory, nil, nil, function(item2)

                                end)
                            end)
                        elseif value == 'Sanguine Restituo' then
                            Entity.Spawner.AddItemToSpawnQueue(sanguinerestituoPrefab, character.Inventory, nil, nil, function(item)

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

                    local spelltype = recievedspell:sub(1, 1)

                    if spelltype == 'E' then

                        local randomnumber = math.random(1, 6)

                        backfire = basicspell_backfires[randomnumber]
                        print(backfire)

                        Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(tostring(backfire)), character.Inventory, nil, nil, function(item)

                        end)
                    
                    elseif spelltype == 'N' then
                        local randomnumber = math.random(1, 2)

                        backfire = godspell_backfires[randomnumber]
                        print(backfire)

                        Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(tostring(backfire)), character.Inventory, nil, nil, function(item)

                        end)
                    else 
                        Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

                        end)
                    end
                end
                successfulcast = false
                recievedspell = ''
            end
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
            if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name == "Casting Hand" then
                    for affliction in characters.CharacterHealth.GetAllAfflictions() do
                        if affliction.Prefab.Identifier == 'manashield' and affliction.Strength == 1 then
                            tempo[characters.Name] = tempo[characters.Name] + 4
                            if tempo[characters.Name] >= 100 then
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
            end
        end
    end)

    Hook.Add("think", "tempodecay", function ()
        tempoticks = tempoticks + 1
        if tempoticks < 30 then return end
        tempoticks = 0

        for key, value in pairs(tempo) do
            if tempo[key] > 0 then
                tempo[key] = value - 1
            end
        end
    end)

    Hook.Add("think", "tempoupdater", function ()
        updateclientticks = updateclientticks + 1
        if updateclientticks < 10 then return end
        updateclientticks = 0
        for _, client in pairs(Client.ClientList) do
            for key, value in pairs(tempo) do
                if key == client.Character.Name and value > 0 then
                    local message = Networking.Start("tempobarupdater")
                    message.WriteString(tempo[key]/100)
                    Networking.Send(message, client.Connection)
                end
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
                if value ~= 'START' and value ~= 'STOP' then
                    for _, characters in pairs(Character.CharacterList) do
                        if characters.Name == value then
                            target = characters
                        end
                    end
                else
                    target = value
                end
            end
        end

        print(spell)
        print(target)

        if spell == 'Trickstus' then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(10))
            target.AIController.objectiveManager.CurrentObjective.Abandon = true
        elseif spell == 'Sanguine' and target == 'START' then
            table.insert(sanguinecasters, client.Character.Name) 
            print('inserted into table')
        elseif spell == 'Sanguine' and target == 'STOP' then
            for index, caster in ipairs(sanguinecasters) do
                if caster == client.Character.Name then
                    table.remove(sanguinecasters, index) 
                    print('removed from table')
                    client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), sanguineafflictionPrefab.Instantiate(3))
                end
            end
        end

    end)

    Hook.Add("think", "sanguinespell", function ()
        sanguineticks = sanguineticks + 1
        if sanguineticks < 100 then return end
        sanguineticks = 0

        for index, caster in ipairs(sanguinecasters) do
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == caster then
                    local casterhull = characters.CurrentHull.Submarine
                    for _, walls in pairs(casterhull.GetWalls(false)) do
                        for _, sections in pairs(walls.Sections) do
                            local sectionpos = sections.Position
                            local index = walls.FindSectionIndex(sectionpos, false, false)
                            if walls.SectionDamage(index) > 0 then
                                walls.SetDamage(index, walls.SectionDamage(index) - 15, characters)
                            end
                        end
                    end
                    for item in casterhull.GetItems(false) do
                        for index, value in ipairs(sanguinerepairs) do
                            if item.Prefab.Identifier == value then
                                item.Condition = item.Condition + 5.5
                            elseif item.Prefab.Identifier == "fuelrod" then
                                if item.ParentInventory ~= nil then
                                    if item.ParentInventory.Owner.Prefab.Identifier == "reactor1" and item.ParentInventory.FindIndex(item) == 0 then
                                        item.Condition = item.Condition + 0.01
                                    end
                                end
                            end
                        end
                    end
                end
            end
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