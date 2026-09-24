

if CLIENT then
    local tomeequip = false
    local initiate_spell = false
    local cooldown = false
    local uniquecast = false
    local shieldtoggle = false
    local closestchar = ''
    local obcillo_fling = false
    local cursordistancetravelled = 0
    local cursorsimpos = nil
    local obcillo_victim_isdead = false
    local index = 1
    local observing = false
    local dominusobserving = false
    local observecharacter = ''
    local observe_snapback = false
    local observecharacterindex = 0
    local tempobreak = false
    local dominusanimation = false
    local dominusanimation_flyin = false
    local dominusanimation_zoomvalue = 1
    local deflight = false
    local inflight = false
    local flight_xvelocity = 0
    local flight_yvelocity = 0
    local moving = false
    local wasanorb = false
    local euruslastpos = nil
    local lastselected = nil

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
    local textBox = GUI.TextBlock(GUI.RectTransform(Vector2(1, 1), menuList_tempotext.Content.RectTransform), "", nil, GUI.Style.Font, GUI.Alignment.Center)
    textBox.TextColor = Color((255), (0), (0))
    textBox.CanBeFocused = false

    local menu_amonrage = GUI.Frame(GUI.RectTransform(Vector2(0.25, 0.1), frame.RectTransform, GUI.Anchor.BottomRight), nil)
    menu_amonrage.CanBeFocused = false
    menu_amonrage.Visible = false
    menu_amonrage.RectTransform.AbsoluteOffset = Point(12, 72)
    local menuContent_amonrage = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.2), menu_amonrage.RectTransform, GUI.Anchor.BottomRight))
    menuContent_amonrage.CanBeFocused = false
    menuContent_amonrage.RectTransform.AbsoluteOffset = Point(12, 72)
    local menuList_amonrage = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_amonrage.RectTransform, GUI.Anchor.BottomRight))
    local progressbar_amonrage = GUI.ProgressBar(GUI.RectTransform(Vector2(0.995, 1), menuList_amonrage.Content.RectTransform), 0, Color((255), (0), (0)), "GUIProgressBar", true)
    progressbar_amonrage.CanBeFocused = false

    Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
        frame.AddToGUIUpdateList()
    end)

    print(Game.GameScreen.Cam.GetPosition())

    Hook.Add("think", "getinput", function ()
        if Character.Controlled == nil then return end
        if Character.Controlled.SpeciesName ~= 'flightorb' then
            observecharacter = Character.Controlled
        end

        if Character.Controlled.HasTalent("amon_jovianbloodline") then
            if menu_amonrage.Visible == false then
                menu_amonrage.Visible = not menu_amonrage.Visible
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
            end
        end

        if menu_amonrage.Visible == true then
            local amonrageprogress = (tonumber(observecharacter.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices"))-1)/10
            if amonrageprogress ~= progressbar_amonrage.BarSize then
                progressbar_amonrage.BarSize = amonrageprogress
            end
        end

        if (tonumber(observecharacter.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices"))-1) >= 10 then
            if PlayerInput.KeyDown(Keys.LeftAlt) then
                if PlayerInput.KeyHit(Keys.G) then
                    local message = Networking.Start("amon_enrage")
                    message.WriteString("im angry!!! rahh!!!")
                    Networking.Send(message)
                end
            end
        end

        for charcterindex, characters in pairs(Character.CharacterList) do
            if characters.Name == Character.Controlled.Name then
                observecharacterindex = charcterindex
            end
        end


        for affliction in Character.Controlled.CharacterHealth.GetAllAfflictions() do
            if affliction.Prefab.Identifier == 'mindfog' or affliction.Prefab.Identifier == 'dominusperception' then
                for _, characters in pairs(Character.CharacterList) do
                    if characters.Name ~= Character.Controlled.Name then
                        characters.InvisibleTimer = 1
                    end
                end
            end
        end

        for _, characters in pairs(Character.CharacterList) do
            if characters.SpeciesName == "illusion_chimera" and Character.Controlled.CharacterHealth.GetAfflictionStrength('slow', 'simulacrum', true) == 0 then
                characters.InvisibleTimer = 1
            elseif characters.CharacterHealth.GetAfflictionStrength('slow', 'velohidden', true) > 0 or characters.CharacterHealth.GetAfflictionStrength('slow', 'flight', true) > 0 or characters.CharacterHealth.GetAfflictionStrength('slow', 'exemplumshadow', true) > 98 then
                characters.InvisibleTimer = 0.01
            elseif characters.CharacterHealth.GetAfflictionStrength('slow', 'flightimmunity', true) > 0 then
                characters.InvisibleTimer = 0.01
            end
            if Character.Controlled.CharacterHealth.GetAfflictionStrength('slow', 'simulacrum', true) > 0 and characters.SpeciesName ~= "illusion_chimera" and characters.ID ~= Character.Controlled.ID then
                local randomnumber = math.random(1, 80)
                if randomnumber == 1 then
                    characters.InvisibleTimer = 0
                else
                    characters.InvisibleTimer = 1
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
                elseif item2 == 'Sanguine Restituo' then
                    local finalmessage = 'Sanguine,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                end
                --menu.Visible = not menu.Visible
                menu_tempo.Visible = not menu_tempo.Visible
                tomeequip = false
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
            else
                if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
                local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
                if item2 == 'Dominus Observe' and Character.Controlled.IsRagdolled == false and Character.Controlled.IsKnockedDown == false and Character.Controlled.IsUnconscious == false then
                    if PlayerInput.SecondaryMouseButtonHeld() and PlayerInput.PrimaryMouseButtonHeld() then
                        dominusobserving = true
                    else
                        dominusobserving = false
                    end
                else
                    dominusobserving = false
                end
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
                index = observecharacterindex
                --menu.Visible = not menu.Visible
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
                    obcillo_fling = false
                    observing = false
                else
                    return 
                end
            end
            
            if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
            local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name

            if PlayerInput.PrimaryMouseButtonHeld() and PlayerInput.SecondaryMouseButtonHeld() and item2 == 'Casting Hand' then
                if initiate_spell == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("INITIAL")
                    Networking.Send(message)
                end
                initiate_spell = true

                if PlayerInput.KeyDown(Keys.F) and shieldtoggle == false then
                    local message = Networking.Start("spellcast")
                    message.WriteString("SHIELD_ON")
                    Networking.Send(message)
                    shieldtoggle = true
                elseif PlayerInput.KeyDown(Keys.F) == false and shieldtoggle == true then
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
            elseif item2 == 'Backfire' or item2 == 'Ignis' or item2 == 'Sagitta' or item2 == 'Trickstus' or item2 == 'Restituo' or item2 == 'Memento' or item2 == 'Armis' or item2 == 'Telorum' or item2 == 'Percutiens' or item2 == 'Snarvindur' or item2 == 'Manus Dei' or item2 == 'Sanguine Restituo' or item2 == 'Crucio' or item2 == 'Obcillo' or item2 == 'Nocere' or item2 == 'Divello' or item2 == 'Observe' or item2 == 'Hystericus' or item2 == 'Simulacrum' or item2 == 'Dominus' or item2 == 'Velo' or item2 == 'Eurus' or item2 == 'Augere' or item2 == 'Exemplum' or item2 == 'Trabem Mortis' or item2 == 'Nuclei Ruina' or item2 == 'Clavis' or item2 == 'Flammula' or item2 == 'penicillus' then
                cooldown = true
            end

            if item2 == 'Trickstus' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                uniquecast = true
            elseif item2 == 'Hystericus' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                local finalmessage = 'Hystericus,' .. closestchar
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Simulacrum' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                local finalmessage = 'Simulacrum,' .. closestchar
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true

            elseif item2 == 'Exemplum' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
                local finalmessage = 'Exemplum,' .. Character.Controlled.Name
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true

            elseif item2 == 'Dominus' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                local finalmessage = 'Dominus,' .. observetarget.Name .. ',INITIAL'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
                dominusanimation = true
                Timer.Wait(controlinceptor, 1000)
                
            elseif item2 == 'Crucio' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                local finalmessage = 'Cruciatus,' .. closestchar
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Crucio' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
                    local finalmessage = 'Cruciatus,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    uniquecast = false
                end
            elseif item2 == 'Obcillo' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false and obcillo_fling == false and cursordistancetravelled <= 12 then
                closestchar = ''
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
                            if characters.Health <= 0 then
                                obcillo_victim_isdead = true
                            end
                        end
                    end
                end
                local finalmessage = 'Obcillo,' .. closestchar .. ',START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Obcillo' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == true then
                if PlayerInput.KeyDown(Keys.A) then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',LEFT'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                elseif PlayerInput.KeyDown(Keys.D) then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',RIGHT'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                elseif PlayerInput.KeyDown(Keys.W) then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',UP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                elseif PlayerInput.KeyDown(Keys.S) then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',DOWN'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                end
            elseif item2 == 'Obcillo' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                    obcillo_victim_isdead = false
                end
            elseif item2 == 'Nocere' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                closestchar = ''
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
                            if characters.Health <= 0 then
                                obcillo_victim_isdead = true
                            end
                        end
                    end
                end
                local finalmessage = 'Nocere,' .. closestchar .. ',START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Nocere' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
                    local finalmessage = 'Nocere,' .. closestchar .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                end
            elseif item2 == 'Divello' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                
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
                local finalmessage = 'Divello,' .. closestchar
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Observe' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false and observing == false and tempobreak == false then
                local finalmessage = 'Observe,' .. Character.Controlled.Name .. ',START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
                observing = true
            elseif item2 == 'Observe' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
                    local finalmessage = 'Observe,' .. Character.Controlled.Name .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    observing = false
                end
            elseif item2 == 'Sanguine Restituo' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false then
                local finalmessage = 'Sanguine,START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
            elseif item2 == 'Sanguine Restituo' and uniquecast == true then
                if PlayerInput.PrimaryMouseButtonHeld() == false or PlayerInput.SecondaryMouseButtonHeld() == false then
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
            if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
                if item2 ~= 'Memento' and item2 ~= 'Sanguine Restituo' and item2 ~= 'Crucio' and item2 ~= 'Obcillo' and item2 ~= 'Nocere' and item2 ~= 'Augere' then
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                elseif item2 == 'Sanguine Restituo' then
                    local finalmessage = 'Sanguine,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                elseif item2 == 'Crucio' then
                    local finalmessage = 'Cruciatus,STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                elseif item2 == 'Obcillo' then
                    local finalmessage = 'Obcillo,' .. closestchar .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_victim_isdead = false
                elseif item2 == 'Nocere' then
                    local finalmessage = 'Nocere,' .. closestchar .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                elseif item2 == 'Augere' then
                    local finalmessage = 'Augere,' .. Character.Controlled.Name .. ',' .. 'nil'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                end
            end
            --menu.Visible = not menu.Visible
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

        function controlinceptor()
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',CONTROL'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end

    end)

    Hook.Add("think", "obcillo_followcurser", function () 
        if Character.Controlled == nil then return end
        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
        local item2 = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
        if uniquecast == false then
            cursordistancetravelled = 0
        end

        if item2 == 'Obcillo' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == true then
            local lastpos = cursorsimpos
            cursorsimpos = Submarine.GetRelativeSimPositionFromWorldPosition(Character.Controlled.CursorWorldPosition, Character.Controlled.Submarine, Character.Controlled.Submarine)
            if obcillo_victim_isdead == false then
                cursordistancetravelled = cursordistancetravelled + getDistance2D(lastpos, cursorsimpos)
                if cursordistancetravelled <= 10 then
                    local message = Networking.Start("obcillocoords")
                    message.WriteString(closestchar .. "," .. cursorsimpos.X .. "," .. cursorsimpos.Y)
                    Networking.Send(message)
                else
                    local finalmessage = 'Obcillo,' .. closestchar .. ',STOP'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    local message = Networking.Start("spellcast")
                    message.WriteString("UNEQUIP")
                    Networking.Send(message)
                    uniquecast = false
                    obcillo_fling = true
                    cursordistancetravelled = 0
                    obcillo_victim_isdead = false
                    lastpos = 0
                    cursorsimpos = 0
                end
            elseif cursordistancetravelled == 0 then
                local message = Networking.Start("obcillocoords")
                message.WriteString(closestchar .. "," .. cursorsimpos.X .. "," .. cursorsimpos.Y)
                Networking.Send(message)
            end
        else
            cursordistancetravelled = 0
            obcillo_victim_isdead = false
            lastpos = 0
            cursorsimpos = 0
        end

        function getDistance2D(v1, v2)
            local dx = v1.x - v2.x
            local dy = v1.y - v2.y
            return math.sqrt(dx * dx + dy * dy)
        end

    end)

    Hook.Add("think", "observefunction", function () 
        if PlayerInput.PrimaryMouseButtonHeld() and uniquecast == true and observing == true and tempobreak == false then
            if PlayerInput.KeyHit(Keys.E) then
                if #Character.CharacterList <= index then
                    index = 1
                    while Character.CharacterList[index].IsDead == true do
                        index = index + 1
                    end
                else
                    index = index + 1
                    while Character.CharacterList[index].IsDead == true do
                        index = index + 1
                        if #Character.CharacterList < index then
                            index = 1
                        end
                    end
                end
            elseif PlayerInput.KeyHit(Keys.Q) then
                if index <= 1 then
                    index = #Character.CharacterList
                    while Character.CharacterList[index].IsDead == true do
                        index = index - 1
                    end
                else
                    index = index - 1
                    while Character.CharacterList[index].IsDead == true do
                        index = index - 1
                        if index <= 1 then
                            index = #Character.CharacterList
                        end
                    end
                end
            end

            print(index .. '/' .. #Character.CharacterList)

            observetarget = Character.CharacterList[index]
            local observetarget_location = observetarget.WorldPosition

            Game.GameScreen.Cam.position = observetarget_location
        elseif PlayerInput.PrimaryMouseButtonHeld() == false and uniquecast == true and observing == true or tempobreak == true then
            uniquecast = false
            tempobreak = false
            local finalmessage = 'Observe,' .. observecharacter.Name .. ',STOP'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
            local message = Networking.Start("spellcast")
            message.WriteString("UNEQUIP")
            Networking.Send(message)
            index = observecharacterindex
            Game.GameScreen.Cam.position = observecharacter.WorldPosition
        elseif dominusobserving == true and PlayerInput.PrimaryMouseButtonHeld() == true and observe_snapback == false then
            local finalmessage = 'Observe_Dominus,' .. observecharacter.Name .. ',START'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
            Game.GameScreen.Cam.position = observetarget.WorldPosition
            observe_snapback = true
        elseif dominusobserving == true and PlayerInput.PrimaryMouseButtonHeld() == false then
            local finalmessage = 'Observe_Dominus,' .. observecharacter.Name .. ',STOP'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
            dominusobserving = false
        elseif observe_snapback == true and dominusobserving == false then
            Game.GameScreen.Cam.position = observecharacter.WorldPosition
            observe_snapback = false
        end

        if dominusobserving == true then
            Game.GameScreen.Cam.position = observetarget.WorldPosition
        end
    end)

    Hook.Add("think", "dominusanimator", function ()
        if dominusanimation == true then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == observetarget.Name then
                    if dominusanimation_flyin == false then
                        Game.GameScreen.Cam.position = characters.AnimController.GetLimb(LimbType.Head).WorldPosition
                        Game.GameScreen.Cam.MaxZoom = 10
                        dominusanimation_zoomvalue = dominusanimation_zoomvalue - 0.0099
                        Game.GameScreen.Cam.Zoom = dominusanimation_zoomvalue
                        if dominusanimation_zoomvalue <= 0.5 then
                            dominusanimation_flyin = true
                        end
                    elseif dominusanimation_flyin == true then
                        Game.GameScreen.Cam.position = characters.AnimController.GetLimb(LimbType.Head).WorldPosition
                        Game.GameScreen.Cam.MaxZoom = 15
                        dominusanimation_zoomvalue = dominusanimation_zoomvalue + 0.4
                        Game.GameScreen.Cam.Zoom = dominusanimation_zoomvalue
                        if dominusanimation_zoomvalue >= 5 then
                            dominusanimation = false
                            dominusanimation_flyin = false
                        end
                    end
                end
            end
        else
            dominusanimation_zoomvalue = 1
            dominusanimation_flyin = false
        end
    end)

    Hook.Add("think", "eurusfunction", function ()
        if Character.Controlled == nil then return end
        if Character.Controlled.SpeciesName == "flightorb" and inflight == true then
            euruslastpos = Character.Controlled.WorldPosition
            wasanorb = true
            local oldmoving = moving
            moving = false
            if PlayerInput.KeyDown(Keys.W) then
                moving = true
            elseif PlayerInput.KeyDown(Keys.A) then
                moving = true
            elseif PlayerInput.KeyDown(Keys.S) then
                moving = true
            elseif PlayerInput.KeyDown(Keys.D) then
                moving = true
            else
                moving = false
            end
            if moving ~= oldmoving then
                local finalmessage = Character.Controlled.ID ..  ',' .. tostring(moving)
                local message = Networking.Start("eurusmovementchecker")
                message.WriteString(finalmessage)
                Networking.Send(message)
            end
        elseif wasanorb == true then
            --Game.GameScreen.Cam.position = euruslastpos
            wasanorb = false
        end
    end)

    Networking.Receive("eurusantispam", function(message)
        local cleanmessage = message.ReadString()

        if cleanmessage == "eurus" then
            inflight = true
        end
    end)

    Hook.Add("think", "augerefunction", function ()
        if Character.Controlled == nil then return end
        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
        local item = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
        if item == 'Augere' then
            if PlayerInput.PrimaryMouseButtonHeld() then
                local selected = Character.Controlled.FocusedItem
                if selected ~= lastselected then
                    local finalmessage = 'Augere,' .. Character.Controlled.Name .. ',' .. tostring(selected.ID)
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                end
                lastselected = selected
            elseif lastselected ~= nil then
                lastselected = nil
                local finalmessage = 'Augere,' .. Character.Controlled.Name .. ',' .. 'nil'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
            end
        end
    end)

    local doors = {
        "door",
        "windoweddoor",
        "hatch",
        "doorwbuttons",
        "windoweddoorwbuttons",
        "hatchwbuttons",
        "smalldoor",
    }

    Hook.Add("think", "clavisfunction", function ()
        if Character.Controlled == nil then return end
        if Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
        local item = Character.Controlled.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
        if item == 'Clavis' then
            if PlayerInput.PrimaryMouseButtonHeld() then
                local selected = Character.Controlled.FocusedItem
                if selected == nil then return end
                if selected.Prefab == nil then return end
                for index, value in ipairs(doors) do
                    if selected.Prefab.Identifier == value then
                        if PlayerInput.KeyHit(Keys.W) then
                            local finalmessage = 'Clavis,' .. selected.ID .. ',' .. 'TOGGLESTATE'
                            local message = Networking.Start("spelleffect")
                            message.WriteString(finalmessage)
                            Networking.Send(message)
                        elseif PlayerInput.KeyHit(Keys.A) then
                            local finalmessage = 'Clavis,' .. selected.ID .. ',' .. 'TOGGLEWELD'
                            local message = Networking.Start("spelleffect")
                            message.WriteString(finalmessage)
                            Networking.Send(message)
                        elseif PlayerInput.KeyHit(Keys.S) then
                            local finalmessage = 'Clavis,' .. selected.ID .. ',' .. 'DESTROY'
                            local message = Networking.Start("spelleffect")
                            message.WriteString(finalmessage)
                            Networking.Send(message)
                        end
                    end
                end
            end
        end
    end)

    Networking.Receive("tempobarupdater", function(message)
        local maxtempo = math.floor(tonumber(observecharacter.GetSkillLevel('magic'))) * 1.5
        recievedtempo = tonumber(message.ReadString())
        progressbar.BarSize = recievedtempo/maxtempo
        local introspection = observecharacter.HasTalent('introspection')
        if introspection then
            textBox.Text = tostring(math.floor(recievedtempo)) .. "/" .. tostring(maxtempo)
        else
            textBox.Text = ""
        end

        Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
            frame.AddToGUIUpdateList()
        end)

    end)

    Networking.Receive("tempobreakcheck", function(message)
        local cleanmessage = message.ReadString()

        if cleanmessage == "tempobreak" then
            tempobreak = true
        end
        
    end)
end

if SERVER then
    local roundhasstarted = false
    local storageticks = 0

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
    local veloPrefab = ItemPrefab.GetItemPrefab("velo")
    local telorumPrefab = ItemPrefab.GetItemPrefab("telorum")
    local snarvindurPrefab = ItemPrefab.GetItemPrefab("snarvindur")
    local eurusPrefab = ItemPrefab.GetItemPrefab("eurus")
    local flightPrefab = AfflictionPrefab.Prefabs["flight"]
    local flightimmunityPrefab = AfflictionPrefab.Prefabs["flightimmunity"]
    local flightanimationPrefab = AfflictionPrefab.Prefabs["flightanimation"]
    local augerePrefab = ItemPrefab.GetItemPrefab("augere")
    local augerepulsePrefab = ItemPrefab.GetItemPrefab("augerepulse")

    local clavisPrefab = ItemPrefab.GetItemPrefab("clavis")
    local upclavisPrefab = AfflictionPrefab.Prefabs["upclavis"]
    local downclavisPrefab = AfflictionPrefab.Prefabs["downclavis"]
    local leftclavisPrefab = AfflictionPrefab.Prefabs["leftclavis"]
    local flammulaPrefab = ItemPrefab.GetItemPrefab("flammula")
    local penicillusPrefab = ItemPrefab.GetItemPrefab("penicillus")
    local bluepaintPrefab = ItemPrefab.GetItemPrefab("bluepaint")
    local redpaintPrefab = ItemPrefab.GetItemPrefab("redpaint")
    local greenpaintPrefab = ItemPrefab.GetItemPrefab("greenpaint")
    local whitepaintPrefab = ItemPrefab.GetItemPrefab("whitepaint")
    local blackpaintPrefab = ItemPrefab.GetItemPrefab("blackpaint")
    local ethanolPrefab = ItemPrefab.GetItemPrefab("ethanol")

    local percutiensPrefab = ItemPrefab.GetItemPrefab("percutiens")
    local manusdeiPrefab = ItemPrefab.GetItemPrefab("manusdei")
    local manusdeifireballPrefab = ItemPrefab.GetItemPrefab("manusdeifireball")
    local sanguinerestituoPrefab = ItemPrefab.GetItemPrefab("sanguinerestituo")
    local sanguineafflictionPrefab = AfflictionPrefab.Prefabs["sanguine"]
    local exemplumPrefab = ItemPrefab.GetItemPrefab("exemplum")
    local exemplumshadowPrefab = AfflictionPrefab.Prefabs["exemplumshadow"]
    local trabemmortisPrefab = ItemPrefab.GetItemPrefab("trabemmortis")
    local nucleiruinaPrefab = ItemPrefab.GetItemPrefab("nucleiruina")
    local nucleusPrefab = ItemPrefab.GetItemPrefab("nucleus")

    local cruciatusPrefab = ItemPrefab.GetItemPrefab("cruciatus")
    local cruciatusafflictionPrefabv1 = AfflictionPrefab.Prefabs["cruciatusv1"]
    local cruciatusafflictionPrefabv2 = AfflictionPrefab.Prefabs["cruciatusv2"]
    local cruciatuskeepalivePrefab = AfflictionPrefab.Prefabs["cruciatuskeepalive"]
    local siphonfinisherPrefab = AfflictionPrefab.Prefabs["siphonfinisher"]
    local siphonPrefab = AfflictionPrefab.Prefabs["siphon"]
    local obcilloPrefab = ItemPrefab.GetItemPrefab("obcillo")
    local obcillocontrolPrefab = AfflictionPrefab.Prefabs["obcillocontrol"]
    local nocerePrefab = ItemPrefab.GetItemPrefab("nocere")
    local stranglePrefab = AfflictionPrefab.Prefabs["strangle"]
    local divelloPrefab = ItemPrefab.GetItemPrefab("divello")
    local enragedPrefab = AfflictionPrefab.Prefabs["amon_enragedmodeaffliction"]
    local enragedanimPrefab = AfflictionPrefab.Prefabs["amon_enragedmodeanimation"]
    local enragedscreamPrefab = AfflictionPrefab.Prefabs["amon_enragedmodescream"]
    
    local divello_amputations = {
        "divelloamputationla",
        "divelloamputationra",
        "divelloamputationll",
        "divelloamputationrl",
    }

    local cruciatus_injuries = {
        "ra_fracture",
        "la_fracture",
        "rl_fracture",
        "ll_fracture",
        "t_fracture",
        "n_fracture",
        "h_fracture",
        "dislocation1",
        "dislocation2",
        "dislocation3",
        "dislocation4"
    }

    local observePrefab = ItemPrefab.GetItemPrefab("observe")
    local hystericusPrefab = ItemPrefab.GetItemPrefab("hystericus")
    local hystericusv1Prefab = AfflictionPrefab.Prefabs["hystericusv1"]
    local hystericuslock1Prefab = ItemPrefab.GetItemPrefab("hystericuslock1")
    local hystericuslock2Prefab = ItemPrefab.GetItemPrefab("hystericuslock2")
    local simulacrumPrefab = ItemPrefab.GetItemPrefab("simulacrum")
    local simulacrumafflictionPrefab = AfflictionPrefab.Prefabs["simulacrum"]
    local dominusPrefab = ItemPrefab.GetItemPrefab("dominus")
    local dominustransitionPrefab = AfflictionPrefab.Prefabs["dominustransition"]
    local dominuspressurePrefab = AfflictionPrefab.Prefabs["inceptorimmunity"]
    local dominussilencedPrefab = AfflictionPrefab.Prefabs["dominussilenced"]
    local dominusblindnessPrefab = AfflictionPrefab.Prefabs["dominusblindness"]
    local dominuspainPrefab = AfflictionPrefab.Prefabs["dominuspain"]
    local dominusconsciousPrefab = AfflictionPrefab.Prefabs["dominusconscious"]
    local dominusperceptionPrefab = AfflictionPrefab.Prefabs["dominusperception"]
    local dominusarmsPrefab = AfflictionPrefab.Prefabs["dominusarms"]
    local dominuslegsPrefab = AfflictionPrefab.Prefabs["dominuslegs"]

    observeOriginalPos = {}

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
    local stunPrefab = AfflictionPrefab.Prefabs["stun"]
    local tempobreakPrefab = AfflictionPrefab.Prefabs["tempobreak"]

    local recievedspell = ''
    
    local spells = {
        EESEE = "Ignis",
        ENESS = "Sagitta",
        ESENNWNE = "Trickstus",
        ENEENW = "Restituo",
        ESE = "Armis",
        ESSEENNESSSW = "Velo",
        ENESSWSE = "Telorum",
        EESWSEENN = "Memento",
        ENEES = "Snarvindur",
        ENNE = "Eurus",
        EESS = "Augere",

        WWNW = "Clavis",
        WSS = "Flammula",
        WNWS = "Penicillus",
        
        NENWWSWNNE = "Percutiens",
        NWNNESEENESS = "Manus Dei",
        NNWSWNNEEESENNENWWSS = "Sanguine Restituo",
        NWWNENWWSWNNNEESEN = "Exemplum",
        NEENESENNWWNWSWSWNNNENNWNEEESE = "Trabem Mortis",
        NNESENNWWSWNNWNEES = "Nuclei Ruina",

        SESW = "Cruciatus",
        SWWSEN = "Obcillo",
        SSENEES = "Nocere",
        SEESWSWWN = "Divello",

        SSE = "Observe",
        SWSEE = "Hystericus",
        SESENES = "Simulacrum",
        SSWSESENNW = "Dominus",
    }

    local riddles = {
        ["What has roots as nobody sees,\nIs taller than trees,\nUp, up it goes,\nAnd yet never grows?\n"] = "mountain",
        ["Thirty white horses on a red hill,\nFirst they champ,\nThen they stamp,\nThen they stand still.\n"] = "teeth",
        ["Voiceless it cries,\nWingless flutters,\nToothless bites,\nMouthless mutters.\n"] = "wind",
        ['An eye in a blue face\nSaw an eye in a green face.\n"That eye is like to this eye"\nSaid the first eye,\n"But in low place,\nNot in high place."\n'] = "sun",
        ['It cannot be seen, cannot be felt,\nCannot be heard, cannot be smelt.\nIt lies behind stars and under hills,\nAnd empty holes it fills.\nIt comes first and follows after,\nEnds life, kills laughter.\n'] = "darkness",
        ['A box without hinges, key, or lid,\nYet golden treasure inside is hid.\n'] = "egg",
        ['Alive without breath,\nAs cold as death;\nNever thirsty, ever drinking,\nAll in mail never clinking.\n'] = "fish",
        ['This thing all things devours:\nBirds, beasts, trees, flowers;\nGnaws iron, bites steel;\nSlays king, ruins town,\nAnd beats high mountain down.\n'] = "time"
    }

    for key, value in pairs(spells) do
        print(key, value)
    end 

    local stoptempodecay = {}

    local magicians = {}
    local newmagecast = true

    local eurus_users = {}
    local eurus_inflight = {}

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

    local cruciatus_victims = {}
    local cruciatus_ticks = 0

    local obcillo_victims = {}
    local obcillo_victims_enhanced = {}
    local obcillo_ticks = 0

    local nocere_victims = {}
    local nocere_ticks = 0

    local observer = {}
    local observe_ticks = 0

    local eurus_ticks = 0

    local augere_users = {}
    local augere_ticks = 0

    local hystericus_victims = {}
    local hystericus_ticks = 0

    local simulacrum_victims = {}

    local illusionist_headspaces = {}
    local dominus_inceptors = {}
    local dominus_victims = {}
    local dominus_ticks = 0

    local bloodlineticks = 0
    local bloodline_menacinglevitate = {}

    local successfulcast = false

    Hook.Patch("Barotrauma.HumanAIController", "IsFriendly", {"Barotrauma.Character", "Barotrauma.Character", "System.Boolean", "System.Boolean"}, function(instance, ptable)
        if ptable["other"].SpeciesName == "illusion_chimera" and ptable["me"].CharacterHealth.GetAfflictionStrength('slow', 'simulacrum', true) == 0 then
            return true
        elseif ptable["other"].CharacterHealth.GetAfflictionStrength('slow', 'flightimmunity', true) == 1 then
            return true
        end
    end, Hook.HookMethodType.After)

    Networking.Receive("spellcast", function(message, client)
        newmagecast = true
        local recieved = message.ReadString()
        print('RECIEVED: ' .. tostring(recieved))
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

            recievedspell = magicians[character.Name]
            local notempogain = false

            for key, value in pairs(tempo) do
                if key == character.Name then
                    local levelzerospells = character.HasTalent('levelzerospells')
                    if levelzerospells then
                        local spelltype = recievedspell:sub(1, 1)
                        if spelltype == 'W' then
                            notempogain = true
                        end
                    end
                    if notempogain ~= true then
                        tempo[key] = value + 3
                        if tempo[key] >= math.floor(tonumber(character.GetSkillLevel('magic'))) * 1.5 then
                            local reckless = character.HasTalent('amon_reckless') 
                            tempo[key] = (math.floor(tonumber(character.GetSkillLevel('magic'))) * 1.5) * 0.7
                            if reckless == false then
                                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                            end
                            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                        end
                    end
                    newmagecast = false
                end
            end

            if newmagecast == true then
                tempo[character.Name] = 3
            end

            if recieved == 'E' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), rightcastPrefab.Instantiate(0.12))
            elseif recieved == 'W' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), leftcastPrefab.Instantiate(0.12))
            elseif recieved == 'N' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), upcastPrefab.Instantiate(0.12))
            elseif recieved == 'S' then
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), downcastPrefab.Instantiate(0.12))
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
                        local neuroplasticity = character.HasTalent('neuroplasticity')
                        print(value)
                        local spelltype = recievedspell:sub(1, 1)
                        if spelltype == 'W' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.02, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.01, false)
                            end
                        elseif spelltype == 'E' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.1, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.05, false)
                            end
                        elseif spelltype == 'S' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.2, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.1, false)
                            end
                        elseif spelltype == 'N' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.5, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.GetSkillLevel('magic')) + 0.25, false)
                            end
                        end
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
                        elseif value == 'Eurus' then
                            Entity.Spawner.AddItemToSpawnQueue(eurusPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Augere' then
                            Entity.Spawner.AddItemToSpawnQueue(augerePrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Clavis' then
                            Entity.Spawner.AddItemToSpawnQueue(clavisPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Flammula' then
                            Entity.Spawner.AddItemToSpawnQueue(flammulaPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Penicillus' then
                            Entity.Spawner.AddItemToSpawnQueue(penicillusPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Percutiens' then
                            Entity.Spawner.AddItemToSpawnQueue(percutiensPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Snarvindur' then
                            Entity.Spawner.AddItemToSpawnQueue(snarvindurPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Cruciatus' then
                            Entity.Spawner.AddItemToSpawnQueue(cruciatusPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Obcillo' then
                            Entity.Spawner.AddItemToSpawnQueue(obcilloPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Divello' then
                            Entity.Spawner.AddItemToSpawnQueue(divelloPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Nocere' then
                            Entity.Spawner.AddItemToSpawnQueue(nocerePrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Observe' then
                            Entity.Spawner.AddItemToSpawnQueue(observePrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Hystericus' then
                            Entity.Spawner.AddItemToSpawnQueue(hystericusPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Simulacrum' then
                            Entity.Spawner.AddItemToSpawnQueue(simulacrumPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Dominus' then
                            Entity.Spawner.AddItemToSpawnQueue(dominusPrefab, character.Inventory, nil, nil, function(item)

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
                        elseif value == 'Velo' then
                            Entity.Spawner.AddItemToSpawnQueue(veloPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Sanguine Restituo' then
                            Entity.Spawner.AddItemToSpawnQueue(sanguinerestituoPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Exemplum' then
                            Entity.Spawner.AddItemToSpawnQueue(exemplumPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Trabem Mortis' then
                            Entity.Spawner.AddItemToSpawnQueue(trabemmortisPrefab, character.Inventory, nil, nil, function(item)

                            end)
                        elseif value == 'Nuclei Ruina' then
                            Entity.Spawner.AddItemToSpawnQueue(nucleiruinaPrefab, character.Inventory, nil, nil, function(item)
                                Entity.Spawner.AddItemToSpawnQueue(nucleusPrefab, item.OwnInventory, nil, nil, function(item2)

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
                    local lawbreaker = character.HasTalent('lawbreaker')
                    local safe = false
                    if lawbreaker then
                        local randomnumber = math.random(1, 10)
                        if randomnumber == 1 then
                            safe = true
                        end
                    end

                    local spelltype = recievedspell:sub(1, 1)

                    if spelltype == 'E' and safe == false then

                        local randomnumber = math.random(1, 6)

                        backfire = basicspell_backfires[randomnumber]
                        print(backfire)
                        
                        Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(tostring(backfire)), character.Inventory, nil, nil, function(item)

                        end)
                    
                    elseif spelltype == 'N' and safe == false then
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
            else 
                stoptempodecay[character.Name] = false
            end
        elseif recieved == 'COOLDOWN' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), spellcastingPrefab.Instantiate(5))
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
            Entity.Spawner.AddItemToSpawnQueue(startPrefab, character.Inventory, nil, nil, function(item)

            end)
            stoptempodecay[character.Name] = false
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
            stoptempodecay[character.Name] = false
        elseif recieved == 'SHIELD_ON' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(1))
        elseif recieved == 'SHIELD_OFF' then
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
        elseif recieved == 'INITIAL' then
            stoptempodecay[character.Name] = true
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
                    if affliction.Prefab.Identifier == 'mindfog' or affliction.Prefab.Identifier == 'dominusperception' then
                        characters.AIController.objectiveManager.CurrentObjective.Abandon = true
                    end
                end

                --if characters.AIController.objectiveManager.CurrentObjective ~= nil then
                    --if characters.AIController.objectiveManager.CurrentObjective.Identifier == "combat" then
                        --if characters.AIController.objectiveManager.CurrentObjective.Enemy.CharacterHealth.GetAfflictionStrength('slow', 'velohidden', true) > 0 then
                            --characters.AIController.objectiveManager.CurrentObjective.Abandon = true
                        --end
                    --end
                --end

            end
        end
    end)

    Hook.Add("think", "manashieldtempo", function ()
        shieldticks = shieldticks + 1
        if shieldticks < 20 then return end
        shieldticks = 0

        for _, characters in pairs(Character.CharacterList) do
            if characters.IsHumanoid == true then
                if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                    if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name == "Casting Hand" then
                        if characters.CharacterHealth.GetAfflictionStrength('slow', 'manashield', true) > 0 then
                            local falliontraining = characters.HasTalent('falliontraining') 
                            if falliontraining then
                                tempo[characters.Name] = tempo[characters.Name] + 2
                            else
                                tempo[characters.Name] = tempo[characters.Name] + 4
                            end
                            if tempo[characters.Name] >= math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5 then
                                local reckless = characters.HasTalent('amon_reckless') 
                                tempo[characters.Name] = (math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) * 0.7
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                                if reckless == false then
                                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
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

    Hook.Add("think", "observetempo", function ()
        observe_ticks = observe_ticks + 1
        if observe_ticks < 20 then return end
        observe_ticks = 0

        for _, characters in pairs(Character.CharacterList) do
            if characters.IsHumanoid == true then
                if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                    if characters.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name == "Observe" then
                        if characters.IsRemotelyControlled == false then
                            tempo[characters.Name] = tempo[characters.Name] + 1
                            if tempo[characters.Name] >= math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5 then
                                local reckless = characters.HasTalent('amon_reckless') 
                                tempo[characters.Name] = (math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) * 0.7
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                                if reckless == false then
                                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                                for _, client in pairs(Client.ClientList) do
                                    for steamid, observername in pairs(observer) do
                                        if client.SteamID == steamid and observername == characters.Name then
                                            client.SetClientCharacter(characters)
                                            observer[client.SteamID] = nil
                                            local message = Networking.Start("tempobreakcheck")
                                            message.WriteString("tempobreak")
                                            Networking.Send(message, client.Connection)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    Hook.Add("think", "eurustempo", function ()
        eurus_ticks = eurus_ticks + 1
        if eurus_ticks < 60 then return end
        eurus_ticks = 0

        for _, characters in pairs(Character.CharacterList) do
            if characters.IsHumanoid == true then
                if characters.CharacterHealth.GetAfflictionStrength('slow', 'flightimmunity', true) > 0 and characters.CharacterHealth.GetAfflictionStrength('slow', 'flightimmunity', true) <= 1 then
                    if characters.IsRemotelyControlled == false then
                        tempo[characters.Name] = tempo[characters.Name] + 1
                        if tempo[characters.Name] >= math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5 then
                            tempo[characters.Name] = (math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) * 0.7
                            local flightorb = nil
                            for flightid, characterid in pairs(eurus_users) do
                                if tostring(characterid) == tostring(characters.ID) then
                                    for _, flighorbcharacter in pairs(Character.CharacterList) do
                                        if tostring(flighorbcharacter.ID) == tostring(flightid) then
                                            flightorb = flighorbcharacter
                                        end
                                    end
                                end
                            end

                            local client = Util.FindClientCharacter(flightorb)

                            characters.TeleportTo(flightorb.WorldPosition)

                            Timer.Wait(function()
                                client.SetClientCharacter(characters)
                                eurus_users[flightorb.ID] = nil
                                flightorb.Kill(CauseOfDeathType.Unknown)
                                Entity.Spawner.AddEntityToRemoveQueue(flightorb)
                                flightorb.Remove()
                            end, 50)

                            local reckless = characters.HasTalent('amon_reckless') 

                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), flightanimationPrefab.Instantiate(1))

                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), flightimmunityPrefab.Instantiate(4))
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                            if reckless == false then
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                            end
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                        end
                    end
                end
            end
        end
    end)

    Hook.Add("think", "tempodecay", function ()
        tempoticks = tempoticks + 1
        if tempoticks < 20 then return end
        tempoticks = 0

        for key, value in pairs(tempo) do
            for _, characters in pairs(Character.CharacterList) do
                if tempo[key] >= 0 and stoptempodecay[characters.Name] == false then
                    local overflowingdam = characters.HasTalent('overflowingdam')
                    local tempodecaynumb = 0.5
                    if overflowingdam then 
                        tempodecaynumb = tempodecaynumb + 0.5
                    end
                    if characters.CharacterHealth.GetAfflictionStrength('talentbuff', 'amon_nightlord', true) > 0 then
                        tempodecaynumb = tempodecaynumb + 0.5
                    end
                    tempo[key] = value - tempodecaynumb
                end
            end
        end
    end)

    Hook.Add("think", "tempoupdater", function ()
        updateclientticks = updateclientticks + 1
        if updateclientticks < 10 then return end
        updateclientticks = 0
        for _, client in pairs(Client.ClientList) do
            for key, value in pairs(tempo) do
                for steamid, observername in pairs(observer) do
                    if steamid == client.SteamID then
                        local message = Networking.Start("tempobarupdater")
                        message.WriteString(tempo[key])
                        Networking.Send(message, client.Connection)
                    end
                end
                if client.Character == nil then return end
                if client.Character.SpeciesName == 'flightorb' and value >= 0 then
                    local message = Networking.Start("tempobarupdater")
                    message.WriteString(tempo[key])
                    Networking.Send(message, client.Connection)
                elseif key == client.Character.Name and value >= 0 then
                    local message = Networking.Start("tempobarupdater")
                    message.WriteString(tempo[key])
                    Networking.Send(message, client.Connection)
                end
            end
        end
    end)

    Hook.Add("think", "jovianbloodlinegiver", function ()
        bloodlineticks = bloodlineticks + 1
        if bloodlineticks < 50 then return end
        bloodlineticks = 0
        for _, characters in pairs(Character.CharacterList) do
            if characters.HasTalent('amon_jovianbloodline') then
                if characters.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices") <= 0 and characters.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 11, "jovianbloodline_sacrifices", true, 11, true)
                    print('given')
                elseif characters.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices") > 1 and characters.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) > 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, -0.1, "jovianbloodline_sacrifices", false)
                    print(characters.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices"))
                elseif characters.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices") <= 1 and characters.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) > 0 then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), enragedPrefab.Instantiate(3))
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 11, "jovianbloodline_sacrifices", true, 11, true)
                    print('removed')
                end
            end
        end
    end)

    Networking.Receive("amon_enrage", function(message, client)
        local character = client.Character
        --character.Info.ResetSavedStatValue("jovianbloodline_sacrifices")
        character.Revive(true, true)
        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Torso), enragedPrefab.Instantiate(1))
        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Torso), enragedanimPrefab.Instantiate(1))
        bloodline_menacinglevitate[character.ID] = character.WorldPosition
        client.SetClientCharacter(nil)
        Timer.Wait(function()
            client.SetClientCharacter(character)
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Torso), enragedscreamPrefab.Instantiate(1))
            bloodline_menacinglevitate[character.ID] = nil
        end, 3300)
        Timer.Wait(function()
            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Torso), enragedanimPrefab.Instantiate(3))
        end, 3200)
    end)

    Hook.Add("think", "amon_enrage_menacinglevitate", function ()
        for _, characters in pairs(Character.CharacterList) do
            for key, value in pairs(bloodline_menacinglevitate) do
                if tostring(key) == tostring(characters.ID) then
                    local leftleg = characters.AnimController.GetLimb(LimbType.LeftLeg)
                    local rightleg = characters.AnimController.GetLimb(LimbType.RightLeg)
                    local simpos = Submarine.GetRelativeSimPositionFromWorldPosition(value, characters.Submarine, characters.Submarine)
                    characters.AnimController.MainLimb.body.MoveToPos(Vector2(simpos.X, simpos.Y+1), 5)
                end
            end
        end
    end)

    Networking.Receive("spelleffect", function(message, client)
        local recieved = message.ReadString()
        local target = nil
        local spell = ''
        local optional_cmd = ''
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
                        elseif tostring(characters.ID) == tostring(value) then
                            target = characters
                        end
                    end
                    for _, item in pairs(Item.ItemList) do
                        if tostring(item.ID) == tostring(value) then
                            target = item
                        end
                    end
                else
                    target = value
                end
            elseif index == 3 then
                optional_cmd = value
            end
        end

        if target == nil then return end

        print(tostring(spell) .. "," .. tostring(target.Name) .. "," .. tostring(optional_cmd))

        if spell == 'Trickstus' then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(10))
            target.AIController.objectiveManager.CurrentObjective.Abandon = true
        elseif spell == 'Eurus' and optional_cmd == "STOP" then
            local user = ''
            for _, characters in pairs(Character.CharacterList) do
                if characters.ID == eurus_users[target.ID] then
                    user = characters
                end
            end
            user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightimmunityPrefab.Instantiate(3))
            user.TeleportTo(target.WorldPosition)
            client.SetClientCharacter(user)

            eurus_users[target.ID] = nil
            target.Kill(CauseOfDeathType.Unknown)
            Entity.Spawner.AddEntityToRemoveQueue(target)
            target.Remove()
        
        elseif spell == 'Augere' then
            if optional_cmd == 'nil' then
                if augere_users[target.ID] ~= nil then
                    local augereitem = nil
                    for _, item in pairs(Item.ItemList) do
                        if tostring(item.ID) == tostring(augere_users[target.ID]) then
                            augereitem = item
                        end
                    end
                    if augereitem.Prefab.Identifier == 'engine' or augereitem.Prefab.Identifier == 'largeengine' then
                        local engineGui = augereitem.GetComponentString("Engine")
                        engineGui.MaxForce = engineGui.MaxForce - 300
                    elseif augereitem.Prefab.Identifier == 'pump' or augereitem.Prefab.Identifier == 'smallpump' then
                        local pumpGui = augereitem.GetComponentString("Pump")
                        pumpGui.MaxFlow = pumpGui.MaxFlow - 300
                    elseif augereitem.Prefab.Identifier == 'reactor1' then
                        local reactorGui = augereitem.GetComponentString("Reactor")
                        reactorGui.MaxPowerOutput = reactorGui.MaxPowerOutput - 300
                        reactorGui.MeltdownDelay = reactorGui.MeltdownDelay - 300
                    end
                end
                augere_users[target.ID] = nil
            else
                augere_users[target.ID] = optional_cmd
                local augereitem = nil
                for _, item in pairs(Item.ItemList) do
                    if tostring(item.ID) == tostring(optional_cmd) then
                        augereitem = item
                    end
                end
                if augereitem.Prefab.Identifier == 'engine' or augereitem.Prefab.Identifier == 'largeengine' then
                    local engineGui = augereitem.GetComponentString("Engine")
                    engineGui.MaxForce = engineGui.MaxForce + 300
                elseif augereitem.Prefab.Identifier == 'pump' or augereitem.Prefab.Identifier == 'smallpump' then
                    local pumpGui = augereitem.GetComponentString("Pump")
                    pumpGui.MaxFlow = pumpGui.MaxFlow + 300
                elseif augereitem.Prefab.Identifier == 'reactor1' then
                    local reactorGui = augereitem.GetComponentString("Reactor")
                    reactorGui.MaxPowerOutput = reactorGui.MaxPowerOutput + 300
                    reactorGui.MeltdownDelay = reactorGui.MeltdownDelay + 300
                end
            end
        
        elseif spell == 'Clavis' then 
            local doorGui = target.GetComponentString("Door")
            if optional_cmd == "TOGGLESTATE" then
                if doorGui.IsOpen == false then
                    doorGui.ShouldBeOpen = true
                elseif doorGui.IsOpen == true then
                    doorGui.ShouldBeOpen = false
                end
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), upclavisPrefab.Instantiate(0.1))
            elseif optional_cmd == "TOGGLEWELD" then
                if doorGui.Stuck ~= 100 then
                    doorGui.Stuck = 100
                elseif doorGui.Stuck == 100 then
                    doorGui.Stuck = 0
                end
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), leftclavisPrefab.Instantiate(0.1))
            elseif optional_cmd == "DESTROY" then
                target.Condition = 0
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), downclavisPrefab.Instantiate(0.1))
            end

        elseif spell == 'Cruciatus' and target ~= "STOP" then
            if target.Health < 0 then
                cruciatus_victims[client.Character.Name] = target.Name
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), cruciatuskeepalivePrefab.Instantiate(1))
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), siphonPrefab.Instantiate(1))
                print('torturable')
            end
        elseif spell == 'Cruciatus' and target == "STOP" then
            for key, value in pairs(cruciatus_victims) do
                if key == client.Character.Name then
                    for _, characters in pairs(Character.CharacterList) do
                        if characters.Name == value then
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), cruciatuskeepalivePrefab.Instantiate(2))
                            characters.Kill(CauseOfDeathType.Unknown)
                            tempo[client.Character.Name] = tempo[client.Character.Name] - 35
                        end
                    end
                end
            end
            cruciatus_victims[client.Character.Name] = nil
            client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), siphonfinisherPrefab.Instantiate(5))
            client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), siphonPrefab.Instantiate(5))
            print('ended the pain')
            if client.Character.Info.GetSavedStatValue(StatTypes.None, "jovianbloodline_sacrifices") ~= 0 then
                client.Character.Info.ChangeSavedStatValue(StatTypes.None, 1, "jovianbloodline_sacrifices", false)
            end

        elseif spell == 'Obcillo' and optional_cmd == "START" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(1))
            if client.Character.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) > 0 then
                obcillo_victims_enhanced[target.Name] = target.SimPosition
            else
                obcillo_victims[target.Name] = target.SimPosition
            end
        elseif spell == 'Obcillo' and optional_cmd == "STOP" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
            obcillo_victims[target.Name] = nil
            obcillo_victims_enhanced[target.Name] = nil
        elseif spell == 'Obcillo' and optional_cmd == "LEFT" then
            print('fling left')
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
            target.AnimController.MainLimb.body.ApplyForce(Vector2(-1,0) * 5000)
            obcillo_victims[target.Name] = nil
            obcillo_victims_enhanced[target.Name] = nil
        elseif spell == 'Obcillo' and optional_cmd == "RIGHT" then
            print('fling left')
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
            target.AnimController.MainLimb.body.ApplyForce(Vector2(1,0) * 5000)
            obcillo_victims[target.Name] = nil
            obcillo_victims_enhanced[target.Name] = nil
        elseif spell == 'Obcillo' and optional_cmd == "UP" then
            print('fling left')
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
            target.AnimController.MainLimb.body.ApplyForce(Vector2(0,1) * 5000)
            obcillo_victims[target.Name] = nil
            obcillo_victims_enhanced[target.Name] = nil
        elseif spell == 'Obcillo' and optional_cmd == "DOWN" then
            print('fling left')
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
            target.AnimController.MainLimb.body.ApplyForce(Vector2(0,-1) * 5000)
            obcillo_victims[target.Name] = nil
            obcillo_victims_enhanced[target.Name] = nil

        elseif spell == 'Nocere' and optional_cmd == "START" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(15))
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stranglePrefab.Instantiate(1))
            nocere_victims[client.Character.Name] = target.Name
        elseif spell == 'Nocere' and optional_cmd == "STOP" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stranglePrefab.Instantiate(3))
            nocere_victims[client.Character.Name] = nil
        
        elseif spell == 'Divello' then
            local amputation_ra = false
            local amputation_la = false
            local amputation_rl = false
            local amputation_ll = false
            for affliction in target.CharacterHealth.GetAllAfflictions() do
                if affliction.Prefab.Identifier == 'tra_amputation' then
                    amputation_ra = true
                elseif affliction.Prefab.Identifier == 'tla_amputation' then
                    amputation_la = true
                elseif affliction.Prefab.Identifier == 'trl_amputation' then
                    amputation_rl = true
                elseif affliction.Prefab.Identifier == 'tll_amputation' then
                    amputation_ll = true
                end
            end
            while true do 
                local randomnumber = math.random(1, 4)

                limbtoamputate = divello_amputations[randomnumber]

                if limbtoamputate == "divelloamputationll" and amputation_ll == false then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(2.5))
                    break
                elseif limbtoamputate == "divelloamputationrl" and amputation_rl == false then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(2.5))
                    break
                elseif limbtoamputate == "divelloamputationla" and amputation_la == false then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(2.5))
                    break
                elseif limbtoamputate == "divelloamputationra" and amputation_ra == false then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(2.5))
                    break
                elseif amputation_ra == true and amputation_la == true and amputation_rl == true and amputation_ll == true then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs["gate_ta_h"].Instantiate(0.1))
                    break
                end
            end
        
        elseif spell == 'Observe' and optional_cmd == "START" then
            print('observe start')
            client.SetClientCharacter(nil)
            observer[client.SteamID] = target.Name

        elseif spell == 'Observe' and optional_cmd == "STOP" then
            print('observe stop')
            client.SetClientCharacter(target)
            observer[client.SteamID] = nil
        
        elseif spell == 'Observe_Dominus' and optional_cmd == "START" then
            client.SetClientCharacter(nil)
        
        elseif spell == 'Observe_Dominus' and optional_cmd == "STOP" then
            client.SetClientCharacter(target) 

        elseif spell == 'Hystericus' then
            -- TODO: per character cooldown so you cant spam it
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), hystericusv1Prefab.Instantiate(6.05))
        elseif spell == 'Simulacrum' then
            local illusion = Character.Create("illusion_chimera", target.WorldPosition, "Robert", nil, 0, false, true)
            illusion.AIController.SelectTarget(target.AiTarget, 1000.0)
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), simulacrumafflictionPrefab.Instantiate(20))
            simulacrum_victims[illusion.ID] = target.ID
        elseif spell == 'Dominus' and optional_cmd == 'INITIAL' then
            local headspaceID = 0
            dominus_inceptors[client.SteamID] = client.Character.Name
            
            for key, value in pairs(illusionist_headspaces) do
                if client.SteamID == key then
                    headspaceID = value
                end
            end

            client.SetClientCharacter(nil)

            for sub in Submarine.Loaded do
                if tostring(sub.ID) == tostring(headspaceID) then
                    

                    local info = CharacterInfo("human", "Dom Cobb", "Dom Cobb", JobPrefab.Get("subconscious"))
                    local spawnPoint = WayPoint.SelectCrewSpawnPoints({info}, sub)[1]
                    local inceptor = Character.Create(info, spawnPoint.WorldPosition, info.Name, 0, false, false)
                    inceptor.TeamID = CharacterTeamType.Team1
                    inceptor.GiveJobItems(false)

                    inceptor.CharacterHealth.ApplyAffliction(inceptor.AnimController.GetLimb(LimbType.Head), dominustransitionPrefab.Instantiate(100))
                    inceptor.CharacterHealth.ApplyAffliction(inceptor.AnimController.GetLimb(LimbType.Head), dominuspressurePrefab.Instantiate(100))

                    dominus_victims[sub.ID] = target.ID

                    local wires = {}
                    local count = 1

                    local skillwires = {}

                    for item in sub.GetItems(false) do
                        if item.Prefab.Identifier == "headspace_emptycomp" then
                            for emptycomp_connection in item.Connections do
                                for wire in emptycomp_connection.Wires do
                                    table.insert(wires, wire) 
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_weapons" then
                            for memcomp_connection in item.Connections do
                                for wire in memcomp_connection.Wires do
                                    skillwires["weapons"] = wire
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_helm" then
                            for memcomp_connection in item.Connections do
                                for wire in memcomp_connection.Wires do
                                    skillwires["helm"] = wire
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_mechanics" then
                            for memcomp_connection in item.Connections do
                                for wire in memcomp_connection.Wires do
                                    skillwires["mechanical"] = wire
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_electrical" then
                            for memcomp_connection in item.Connections do
                                for wire in memcomp_connection.Wires do
                                    skillwires["electrical"] = wire
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_medicals" then
                            for memcomp_connection in item.Connections do
                                for wire in memcomp_connection.Wires do
                                    skillwires["medical"] = wire
                                end
                            end
                        end
                    end


                    local targetIndex = math.random(1, 8)
                    local currentIndex = 0
                    local riddle = ''
                    local riddleanswer = ''

                    for key, value in pairs(riddles) do
                        currentIndex = currentIndex + 1
                        if currentIndex == targetIndex then
                            riddle = key
                            riddleanswer = value
                            break
                        end
                    end

                    for item in sub.GetItems(false) do
                        if item.Prefab.Identifier == "headspace_junctionbox_mind" then
                            local connectionPanel = item.GetComponentString("ConnectionPanel")
                            for connection in item.Connections do
                                if connection.DefaultDisplayName ~= "power" then
                                    connection.ClearConnections()
                                end

                                if connection.DefaultDisplayName == "Pain" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominuspain', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('pain')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                elseif connection.DefaultDisplayName == "Conscious" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominusconscious', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('Conscious')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                elseif connection.DefaultDisplayName == "Perception" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominusperception', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('Perception')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_body" then
                            local connectionPanel = item.GetComponentString("ConnectionPanel")
                            for connection in item.Connections do
                                if connection.DefaultDisplayName ~= "power" then
                                    connection.ClearConnections()
                                end

                                if connection.DefaultDisplayName == "Arms" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominusarms', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('arms')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                elseif connection.DefaultDisplayName == "Legs" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominuslegs', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('legs')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                elseif connection.DefaultDisplayName == "Sight" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominusblindness', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('sight')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                elseif connection.DefaultDisplayName == "Speech" then
                                    local affliction = target.CharacterHealth.GetAfflictionStrength('slow', 'dominussilenced', true)
                                    if affliction == 0 then
                                        connection.ConnectWire(wires[count])
                                        print('speech')
                                    else
                                        AddDisconnectedWire(connectionPanel, wires[count])
                                    end
                                    count = count + 1
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_team" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName ~= "power" then
                                    connection.ClearConnections()
                                end

                                if connection.DefaultDisplayName == "Friendly" and target.TeamID == 1 then
                                    if target.TeamID == 1 then
                                        connection.ConnectWire(wires[count])
                                        count = count + 1
                                        print('Friendly')
                                    end
                                end
                                if connection.DefaultDisplayName == "Hostile" and target.TeamID == 2 then
                                    if target.TeamID == 2 then
                                        connection.ConnectWire(wires[count])
                                        count = count + 1
                                        print('Hostile')
                                    end
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_skill" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName ~= "power" then
                                    connection.ClearConnections()
                                end

                                if connection.DefaultDisplayName == "Weapons" then
                                    connection.ConnectWire(skillwires["weapons"])
                                elseif connection.DefaultDisplayName == "Helm" then
                                    connection.ConnectWire(skillwires["helm"])
                                elseif connection.DefaultDisplayName == "Mechanics" then
                                    connection.ConnectWire(skillwires["mechanical"])
                                elseif connection.DefaultDisplayName == "Electrical" then
                                    connection.ConnectWire(skillwires["electrical"])
                                elseif connection.DefaultDisplayName == "Medical" then
                                    connection.ConnectWire(skillwires["medical"])
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_weapons" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(math.floor(target.Info.Job.GetSkillLevel("weapons"))), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                    print(MemoryComponent.Value)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_helm" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(math.floor(target.Info.Job.GetSkillLevel("helm"))), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_mechanics" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(math.floor(target.Info.Job.GetSkillLevel("mechanical"))), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_electrical" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(math.floor(target.Info.Job.GetSkillLevel("electrical"))), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_medicals" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(math.floor(target.Info.Job.GetSkillLevel("medical"))), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_riddlequestion" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(riddle), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_memorycomp_riddle" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "signal_in" then
                                    local MemoryComponent = item.GetComponentString("MemoryComponent")
                                    local signal = Signal(tostring(riddleanswer), 0, nil, item, 1.0, 1.0)
                                    MemoryComponent.ReceiveSignal(signal, connection)
                                end
                            end
                        end
                    end
                    print(count)
                end
            end
        
        elseif spell == 'Dominus' and optional_cmd == 'CONTROL' then
            for _, characters in pairs(Character.CharacterList) do
                if characters.Name == 'Dom Cobb' then
                    client.SetClientCharacter(characters)
                end
            end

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
        elseif spell == 'Exemplum' then
            local info = CharacterInfo("human", "Clone 1", "Clone 1", JobPrefab.Get("clone"))
            local clone = Character.Create(info, Vector2(target.CurrentHull.WorldPosition.X + 40, target.CurrentHull.WorldPosition.Y), info.Name, 0, false, true)
            clone.TeamID = CharacterTeamType.Team1
            clone.GiveJobItems(false)
            clone.CharacterHealth.ApplyAffliction(clone.AnimController.GetLimb(LimbType.Head), exemplumshadowPrefab.Instantiate(100))

            local info2 = CharacterInfo("human", "Clone 2", "Clone 2", JobPrefab.Get("clone"))
            local clone2 = Character.Create(info2, Vector2(target.CurrentHull.WorldPosition.X - 40, target.CurrentHull.WorldPosition.Y), info2.Name, 0, false, true)
            clone2.TeamID = CharacterTeamType.Team1
            clone2.GiveJobItems(false)
            clone2.CharacterHealth.ApplyAffliction(clone2.AnimController.GetLimb(LimbType.Head), exemplumshadowPrefab.Instantiate(100))
        end

        function delayedHystericus()
            local dx = v1.x - v2.x
            local dy = v1.y - v2.y
            return math.sqrt(dx * dx + dy * dy)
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

    Hook.Add("think", "exemplumspell", function ()

        for _, characters in pairs(Character.CharacterList) do
            if characters.JobIdentifier == "clone" and characters.CharacterHealth.GetAfflictionStrength('slow', 'exemplumshadow', true) == 0 then
                characters.Kill(CauseOfDeathType.Unknown)
                Entity.Spawner.AddEntityToRemoveQueue(characters)
                characters.Remove()
            end
        end

        for _, item in pairs(Item.ItemList) do
            if item.Prefab.Identifier == 'exemplum_screwdriver' or item.Prefab.Identifier == 'exemplum_wrench' or item.Prefab.Identifier == 'exemplum_repair' then
                if item.ParentInventory == nil then
                    Entity.Spawner.AddEntityToRemoveQueue(item)
                    item.Remove()
                elseif item.ParentInventory.Owner.Prefab.Identifier == 'human' then
                    if item.ParentInventory.Owner.JobIdentifier ~= "clone" then
                        Entity.Spawner.AddEntityToRemoveQueue(item)
                        item.Remove()
                    end
                end
            end
        end
        
    end)

    Hook.Add("think", "cruciatusspell", function ()
        cruciatus_ticks = cruciatus_ticks + 1
        if cruciatus_ticks < 70 then return end
        cruciatus_ticks = 0

        for key, value in pairs(cruciatus_victims) do
            for _, characters in pairs(Character.CharacterList) do
                if value == characters.Name then
                    local randomnumber = math.random(0, 1)
                    if randomnumber == 0 then
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), cruciatusafflictionPrefabv1.Instantiate(0.15))
                    elseif randomnumber == 1 then 
                        characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), cruciatusafflictionPrefabv2.Instantiate(0.15))
                    end

                    local randomnumber = math.random(1, 11)

                    injury = cruciatus_injuries[randomnumber]

                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), AfflictionPrefab.Prefabs[injury].Instantiate(6))

                end
            end
        end
        
    end)

    Hook.Add("think", "obcillospell", function ()

        for key, value in pairs(obcillo_victims) do
            for _, characters in pairs(Character.CharacterList) do
                if key == characters.Name then
                    --local direction = Vector2.Normalize(Vector2(value.X,value.Y - 20) - characters.WorldPosition)
                    --print(direction)
                    
                    --characters.AnimController.MainLimb.body.ApplyForce(direction * -3000)
                    characters.AnimController.MainLimb.body.MoveToPos(value, 1.7)
                    for _, walls in pairs(Structure.WallList) do
                        for _, sections in pairs(walls.Sections) do
                            local sectionpos = sections.Position
                            if math.floor(math.sqrt((characters.WorldPosition.X - sections.WorldPosition.X)^2 + (characters.WorldPosition.Y - sections.WorldPosition.Y)^2)) <= 70 then
                                local index = walls.FindSectionIndex(sectionpos, false, false)
                                walls.SetDamage(index, walls.SectionDamage(index) + math.abs(characters.AnimController.MainLimb.body.AngularVelocity), characters)
                            end
                        end
                    end
                end
            end
        end
        for key, value in pairs(obcillo_victims_enhanced) do
            for _, characters in pairs(Character.CharacterList) do
                if key == characters.Name then
                    --local direction = Vector2.Normalize(Vector2(value.X,value.Y - 20) - characters.WorldPosition)
                    --print(direction)
                    
                    --characters.AnimController.MainLimb.body.ApplyForce(direction * -3000)
                    characters.AnimController.MainLimb.body.MoveToPos(value, 4)
                    for _, walls in pairs(Structure.WallList) do
                        for _, sections in pairs(walls.Sections) do
                            local sectionpos = sections.Position
                            if math.floor(math.sqrt((characters.WorldPosition.X - sections.WorldPosition.X)^2 + (characters.WorldPosition.Y - sections.WorldPosition.Y)^2)) <= 70 then
                                local index = walls.FindSectionIndex(sectionpos, false, false)
                                walls.SetDamage(index, walls.SectionDamage(index) + math.abs(characters.AnimController.MainLimb.body.AngularVelocity), characters)
                            end
                        end
                    end
                end
            end
        end
        
    end)

    Hook.Add("think", "augerespell", function ()
        augere_ticks = augere_ticks + 1
        if augere_ticks < 50 then return end
        augere_ticks = 0
        for characterid, itemid in pairs(augere_users) do
            local augereitem = nil
            for _, item in pairs(Item.ItemList) do
                if tostring(item.ID) == tostring(itemid) then
                    augereitem = item
                end
            end
            augereitem.Condition = augereitem.Condition + 7.5
            Entity.Spawner.AddItemToSpawnQueue(augerepulsePrefab, augereitem.WorldPosition, nil, nil, function(item)

            end)
            for _, characters in pairs(Character.CharacterList) do
                if characters.IsHumanoid == true then
                    if tostring(characters.ID) == tostring(characterid) then
                        tempo[characters.Name] = tempo[characters.Name] + 2
                        if tempo[characters.Name] >= math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5 then
                            local reckless = characters.HasTalent('amon_reckless') 
                            tempo[characters.Name] = (math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) * 0.7
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                            if reckless == false then
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                            end
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                        end
                    end
                end
            end
        end
    end)

    Hook.Add("think", "eurusspell", function ()

        for _, characters in pairs(Character.CharacterList) do
            if characters.CharacterHealth.GetAfflictionStrength('slow', 'flight', true) > 0 then
                --local direction = Vector2.Normalize(Vector2(value.X,value.Y - 20) - characters.WorldPosition)
                --print(direction)
                
                --characters.AnimController.MainLimb.body.ApplyForce(direction * -3000)
                if eurus_inflight[tostring(characters.ID)] == "false" then
                    characters.AnimController.Collider.FarseerBody.IgnoreGravity = true
                elseif eurus_inflight[tostring(characters.ID)] == "true" then
                    characters.AnimController.Collider.FarseerBody.IgnoreGravity = false
                end
                characters.AnimController.Collider.farseerBody.Awake = true
                --for _, character in pairs(Character.CharacterList) do
                    --if tostring(character.ID) == tostring(eurus_users[characters.ID]) then
                        --character.TeleportTo(characters.WorldPosition)
                    --end
                --end
            end
        end
        
    end)

    Networking.Receive("eurusmovementchecker", function(message, client)
        local recieved = message.ReadString()
        local target = ''
        local moving = false
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                target = value
            elseif index == 2 then
                moving = value
            end
        end

        eurus_inflight[target] = moving
    end)

    Hook.Add("think", "nocerespell", function ()

        for key, value in pairs(nocere_victims) do
            for _, magicman in pairs(Character.CharacterList) do
                if key == magicman.Name then
                    for _, victim in pairs(Character.CharacterList) do
                        if value == victim.Name then
                            local leftofuser = Vector2(magicman.WorldPosition.X - 10, magicman.WorldPosition.Y)
                            local rightofuser = Vector2(magicman.WorldPosition.X + 10, magicman.WorldPosition.Y)
                            if magicman.IsFacing(leftofuser) then
                                victim.AnimController.MainLimb.body.MoveToPos(Vector2(magicman.SimPosition.X - 1, magicman.SimPosition.Y + 1.2), 3)
                            elseif magicman.IsFacing(rightofuser) then
                                victim.AnimController.MainLimb.body.MoveToPos(Vector2(magicman.SimPosition.X + 1, magicman.SimPosition.Y + 1.2), 3)
                            end
                            tempo[magicman.Name] = tempo[magicman.Name] + 0.05
                            if tempo[magicman.Name] >= math.floor(tonumber(magicman.GetSkillLevel('magic'))) * 1.5 then
                                local reckless = magicman.HasTalent('amon_reckless') 
                                tempo[magicman.Name] = (math.floor(tonumber(magicman.GetSkillLevel('magic'))) * 1.5) * 0.7
                                if reckless == false then
                                    magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
                                magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                                magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), neurotraumaPrefab.Instantiate(20))
                                magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))
                                victim.CharacterHealth.ApplyAffliction(victim.AnimController.GetLimb(LimbType.Torso), stranglePrefab.Instantiate(3))
                                nocere_victims[victim.Name] = nil
                            end
                        end
                    end
                end
            end
        end

    end)
    
    Hook.Add("think", "hystericusspam", function ()
        hystericus_ticks = hystericus_ticks + 1
        if hystericus_ticks < 35 then return end
        hystericus_ticks = 0

        for _, character in pairs(Character.CharacterList) do
            if character.IsBot == true and character.AIController.objectiveManager ~= false then
                if character.AIController.objectiveManager.CurrentObjective ~= nil then
                    if character.AIController.objectiveManager.CurrentObjective.Identifier == 'combat' then
                        if character.AIController.objectiveManager.CurrentObjective.Enemy.SpeciesName == 'illusion_chimera' then
                            --character.AIController.objectiveManager.CurrentObjective.Abandon = true
                            --print('abandoned')
                        end
                    end
                end
            end
            local affliction = character.CharacterHealth.GetAfflictionStrength('slow', 'hystericusv1', true)
            if affliction <= 6 and affliction ~= 0 then
                character.Speak("PLEASE!", ChatMessageType.Default)
            end
        end
        
    end)

    Hook.Add("think", "hystericusspell", function ()

        for _, character in pairs(Character.CharacterList) do
            local hysterical = false
            local affliction = character.CharacterHealth.GetAfflictionStrength('slow', 'hystericusv1', true)
            if affliction <= 6 and affliction ~= 0 then
                hysterical = true

                if character.IsBot == true then
                    character.AIController.Enabled = false
                    if character.IsHumanoid == true then
                        if character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                            local righthand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                            righthand.Drop()
                        end

                        if character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand) ~= nil then
                            local lefthand = character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand)
                            lefthand.Drop()
                        end
                    end
                end

                if character.IsHumanoid == true then
                    if character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                        local righthand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                        if righthand.Prefab.Identifier ~= 'hystericuslock1' then
                            righthand.Drop()
                            Entity.Spawner.AddItemToSpawnQueue(hystericuslock1Prefab, character.Inventory, nil, nil, function(item)

                            end)
                        end
                    else
                        Entity.Spawner.AddItemToSpawnQueue(hystericuslock1Prefab, character.Inventory, nil, nil, function(item)

                        end)
                    end
                    if character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand) ~= nil then
                        local lefthand = character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand)
                        if lefthand.Prefab.Identifier ~= 'hystericuslock2' then
                            lefthand.Drop()
                            Entity.Spawner.AddItemToSpawnQueue(hystericuslock2Prefab, character.Inventory, nil, nil, function(item)

                            end)
                        end
                    else
                        Entity.Spawner.AddItemToSpawnQueue(hystericuslock2Prefab, character.Inventory, nil, nil, function(item)

                        end)
                    end
                end
            end
            if hysterical == false then
                if character.IsHumanoid == true then
                    if character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) ~= nil then
                        local righthand = character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand)
                        if righthand.Prefab.Identifier == 'hystericuslock1' then
                            Entity.Spawner.AddEntityToRemoveQueue(righthand)
                            righthand.Remove()
                            if character.IsPlayer == false then
                                character.AIController.Enabled = true
                            end
                        end
                    end
                    if character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand) ~= nil then
                        local lefthand = character.Inventory.GetItemInLimbSlot(InvSlotType.LeftHand)
                        if lefthand.Prefab.Identifier == 'hystericuslock2' then
                            Entity.Spawner.AddEntityToRemoveQueue(lefthand)
                            lefthand.Remove()
                            if character.IsPlayer == false then
                                character.AIController.Enabled = true
                            end
                        end
                    end
                end
            end
        end
        
    end)

    Hook.Add("think", "simulacrumspell", function ()
        for illusionID, targetID in pairs(simulacrum_victims) do
            local illusion = ''
            local target = ''
            for _, character in pairs(Character.CharacterList) do
                if illusionID == character.ID then
                    illusion = character
                elseif targetID == character.ID then
                    target = character
                end
            end
            if illusion ~= nil and target ~= nil then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'simulacrum', true) > 0 and target.IsDead == false and target.IsUnconscious == false then
                    illusion.AIController.SelectTarget(target.AiTarget, 1000.0)
                else
                    illusion.Kill(CauseOfDeathType.Unknown)
                    Entity.Spawner.AddEntityToRemoveQueue(illusion)
                    illusion.Remove()
                    simulacrum_victims[illusion.ID] = nil
                end
            end
        end
    end)

    Networking.Receive("obcillocoords", function(message, client)
        local recieved = message.ReadString()
        local target = ''
        local cursorposX = nil
        local cursorposY = nil
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                target = value
            elseif index == 2 then
                cursorposX = value
            elseif index == 3 then
                cursorposY = value
            end
        end

        local cursorpos = Vector2(tonumber(cursorposX), tonumber(cursorposY))

        if client.Character.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) > 0 then
            obcillo_victims_enhanced[target] = cursorpos
        else
            obcillo_victims[target] = cursorpos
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

    Hook.Add("penicilluspaint", function(effect, deltaTime, item, targets, worldPosition, element)
        local caster = item.ParentInventory.Owner
        
        local paintcolour = element.GetAttributeString("custom", "default value")
        for paint in item.OwnInventory.GetAllItems(false) do
            Entity.Spawner.AddEntityToRemoveQueue(paint)
            paint.Remove()
        end     
        if paintcolour == 'blue' then
            Entity.Spawner.AddItemToSpawnQueue(bluepaintPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        elseif paintcolour == 'red' then
            Entity.Spawner.AddItemToSpawnQueue(redpaintPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        elseif paintcolour == 'green' then
            Entity.Spawner.AddItemToSpawnQueue(greenpaintPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        elseif paintcolour == 'white' then
            Entity.Spawner.AddItemToSpawnQueue(whitepaintPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        elseif paintcolour == 'black' then
            Entity.Spawner.AddItemToSpawnQueue(blackpaintPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        elseif paintcolour == 'ethanol' then
            Entity.Spawner.AddItemToSpawnQueue(ethanolPrefab, item.OwnInventory, nil, nil, function(item2)

            end)
        end
    end)

    Hook.Add("eurushook", function(effect, deltaTime, item, targets, worldPosition, element)
        local user = item.ParentInventory.Owner
        local userclient = Util.FindClientCharacter(user)
        local flightorb = Character.Create("flightorb", user.WorldPosition, "???", nil, 0, false, true)
        eurus_users[flightorb.ID] = user.ID
        flightorb.CharacterHealth.ApplyAffliction(flightorb.AnimController.GetLimb(LimbType.Torso), flightPrefab.Instantiate(1))
        user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightimmunityPrefab.Instantiate(1))
        user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightanimationPrefab.Instantiate(1))
        userclient.SetClientCharacter(flightorb)
        local message = Networking.Start("eurusantispam")
        message.WriteString("eurus")
        Networking.Send(message, userclient.Connection)
    end)

    Hook.Add("eurusleave", function(effect, deltaTime, item, targets, worldPosition, element)
        local washurt = false
        local flightorb = nil
        if tostring(item) == 'flightorb' then
            flightorb = item
            washurt = true
        else
            flightorb = item.ParentInventory.Owner
        end
        local client = Util.FindClientCharacter(flightorb)
        local user = nil
        for _, character in pairs(Character.CharacterList) do
            if tostring(character.ID) == tostring(eurus_users[flightorb.ID]) then
                user = character
            end
        end

        if user == nil then return end

        user.TeleportTo(flightorb.WorldPosition)

        Timer.Wait(function()
            client.SetClientCharacter(user)
            eurus_users[flightorb.ID] = nil
            flightorb.Kill(CauseOfDeathType.Unknown)
            Entity.Spawner.AddEntityToRemoveQueue(flightorb)
            flightorb.Remove()
        end, 50)

        user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightanimationPrefab.Instantiate(1))

        if washurt == true then
            user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightimmunityPrefab.Instantiate(3.5))
        else
            user.CharacterHealth.ApplyAffliction(user.AnimController.GetLimb(LimbType.Torso), flightimmunityPrefab.Instantiate(3))
        end
    end)

    Hook.Add("returndevice", function(effect, deltaTime, item, targets, worldPosition, element)
        local user = item.ParentInventory.Owner
        local target = ''
        local userclient = ''
        local ogcharacter = ''
        local currentheadspace = ''

        for key, value in pairs(dominus_inceptors) do
            for _, client in pairs(Client.ClientList) do
                if client.SteamID == key then
                    userclient = client
                end
            end
            for _, character in pairs(Character.CharacterList) do
                if character.Name == value then
                    ogcharacter = character
                end
            end     
        end

        for key, value in pairs(illusionist_headspaces) do
            if tostring(userclient.SteamID) == tostring(key) then
                currentheadspace = illusionist_headspaces[userclient.SteamID]
            end
        end

        for key, value in pairs(dominus_victims) do
            if tostring(key) == tostring(currentheadspace) then
                for _, character in pairs(Character.CharacterList) do
                    if tostring(character.ID) == tostring(dominus_victims[key]) then
                        target = character
                    end
                end
                dominus_victims[key] = nil
            end
        end

        for sub in Submarine.Loaded do
            if tostring(sub.ID) == tostring(currentheadspace) then
                for item in sub.GetItems(false) do
                    if item.Prefab.Identifier == "headspace_memorycomp_weapons" then
                        local MemoryComponent = item.GetComponentString("MemoryComponent")
                        target.Info.SetSkillLevel("weapons", tonumber(MemoryComponent.Value), false)
                    elseif item.Prefab.Identifier == "headspace_memorycomp_helm" then
                        local MemoryComponent = item.GetComponentString("MemoryComponent")
                        target.Info.SetSkillLevel("helm", tonumber(MemoryComponent.Value), false)
                    elseif item.Prefab.Identifier == "headspace_memorycomp_mechanics" then
                        local MemoryComponent = item.GetComponentString("MemoryComponent")
                        target.Info.SetSkillLevel("mechanical", tonumber(MemoryComponent.Value), false)
                    elseif item.Prefab.Identifier == "headspace_memorycomp_electrical" then
                        local MemoryComponent = item.GetComponentString("MemoryComponent")
                        target.Info.SetSkillLevel("electrical", tonumber(MemoryComponent.Value), false)
                    elseif item.Prefab.Identifier == "headspace_memorycomp_medicals" then
                        local MemoryComponent = item.GetComponentString("MemoryComponent")
                        target.Info.SetSkillLevel("medical", tonumber(MemoryComponent.Value), false)
                    end
                end
            end
        end

        ogcharacter.CharacterHealth.ApplyAffliction(ogcharacter.AnimController.GetLimb(LimbType.Head), dominustransitionPrefab.Instantiate(100))
        userclient.SetClientCharacter(nil)
        userclient.SetClientCharacter(ogcharacter)

        user.Kill(CauseOfDeathType.Unknown)
        Entity.Spawner.AddEntityToRemoveQueue(user)
        user.Remove()
        dominus_inceptors[userclient.SteamID] = nil
        
    end)

    Hook.Add("roundEnd", "reset stuff", function ()
        roundhasstarted = false
    end)

    Hook.Add("roundStart", "start stuff", function ()
        roundhasstarted = true
    end)

    Hook.Add("think", "dominusupdater", function ()
        if roundhasstarted == false then return end
        dominus_ticks = dominus_ticks + 1
        if dominus_ticks < 35 then return end
        dominus_ticks = 0

        for sub in Submarine.Loaded do
            local targetcharacter = ''
            for subid, targetid in pairs(dominus_victims) do
                if tostring(sub.ID) == tostring(subid) then
                    for _, character in pairs(Character.CharacterList) do
                        if tostring(character.ID) == tostring(targetid) then
                            targetcharacter = character
                        end
                    end

                    for item in sub.GetItems(false) do
                        if item.Prefab.Identifier == "headspace_junctionbox_team" then
                            for connection in item.Connections do
                                for wire in connection.Wires do
                                    if connection.DefaultDisplayName == "Friendly" then
                                        targetcharacter.TeamID = 1
                                    elseif connection.DefaultDisplayName == "Hostile" then
                                        targetcharacter.TeamID = 2
                                    end
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_body" then
                            for connection in item.Connections do
                                local activated = false
                                for wire in connection.Wires do
                                    activated = true
                                end
                                if connection.DefaultDisplayName == "Arms" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusarms', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusarmsPrefab.Instantiate(1))
                                            print('unarmed')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusarms', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusarmsPrefab.Instantiate(3))
                                            print('armed')
                                        end
                                    end
                                elseif connection.DefaultDisplayName == "Legs" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominuslegs', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominuslegsPrefab.Instantiate(1))
                                            print('unlegged')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominuslegs', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominuslegsPrefab.Instantiate(3))
                                            print('legged')
                                        end
                                    end
                                elseif connection.DefaultDisplayName == "Speech" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominussilenced', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominussilencedPrefab.Instantiate(1))
                                            print('muted')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominussilenced', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominussilencedPrefab.Instantiate(3))
                                            print('unmuted')
                                        end
                                    end
                                elseif connection.DefaultDisplayName == "Sight" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusblindness', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusblindnessPrefab.Instantiate(1))
                                            print('blinded')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusblindness', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusblindnessPrefab.Instantiate(3))
                                            print('unblinded')
                                        end
                                    end
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_mind" then
                            for connection in item.Connections do
                                local activated = false
                                for wire in connection.Wires do
                                    activated = true
                                end
                                
                                if connection.DefaultDisplayName == "Pain" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominuspain', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominuspainPrefab.Instantiate(1))
                                            print('unpained')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominuspain', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominuspainPrefab.Instantiate(3))
                                            print('pained')
                                        end
                                    end
                                elseif connection.DefaultDisplayName == "Conscious" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusconscious', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusconsciousPrefab.Instantiate(1))
                                            print('unconscious')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusconscious', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusconsciousPrefab.Instantiate(3))
                                            print('conscious')
                                        end
                                    end
                                elseif connection.DefaultDisplayName == "Perception" then
                                    if activated == false then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusperception', true)
                                        if affliction == 0 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusperceptionPrefab.Instantiate(1))
                                            print('unperceptive')
                                        end
                                    elseif activated == true then
                                        local affliction = targetcharacter.CharacterHealth.GetAfflictionStrength('slow', 'dominusperception', true)
                                        if affliction == 1 then
                                            targetcharacter.CharacterHealth.ApplyAffliction(targetcharacter.AnimController.GetLimb(LimbType.Head), dominusperceptionPrefab.Instantiate(3))
                                            print('perceptive')
                                        end
                                    end
                                end
                            end
                        elseif item.Prefab.Identifier == "headspace_junctionbox_skill" then
                            for connection in item.Connections do
                                if connection.DefaultDisplayName == "Weapons" then
                                    local weaponstotal = 0
                                    for wire in connection.Wires do
                                        for memcomp in wire.connections do
                                            if memcomp.item.Prefab.Identifier ~= "headspace_junctionbox_skill" then
                                                local MemoryComponent = memcomp.item.GetComponentString("MemoryComponent")
                                                weaponstotal = weaponstotal + tonumber(MemoryComponent.Value)
                                            end
                                        end
                                    end
                                    targetcharacter.Info.SetSkillLevel("weapons", tonumber(weaponstotal), false)
                                elseif connection.DefaultDisplayName == "Helm" then
                                    local helmtotal = 0
                                    for wire in connection.Wires do
                                        for memcomp in wire.connections do
                                            if memcomp.item.Prefab.Identifier ~= "headspace_junctionbox_skill" then
                                                local MemoryComponent = memcomp.item.GetComponentString("MemoryComponent")
                                                helmtotal = helmtotal + tonumber(MemoryComponent.Value)
                                            end
                                        end
                                    end
                                    targetcharacter.Info.SetSkillLevel("helm", tonumber(helmtotal), false)
                                elseif connection.DefaultDisplayName == "Mechanics" then
                                    local mechanicstotal = 0
                                    for wire in connection.Wires do
                                        for memcomp in wire.connections do
                                            if memcomp.item.Prefab.Identifier ~= "headspace_junctionbox_skill" then
                                                local MemoryComponent = memcomp.item.GetComponentString("MemoryComponent")
                                                mechanicstotal = mechanicstotal + tonumber(MemoryComponent.Value)
                                            end
                                        end
                                    end
                                    targetcharacter.Info.SetSkillLevel("mechanical", tonumber(mechanicstotal), false)
                                elseif connection.DefaultDisplayName == "Electrical" then
                                    local electricaltotal = 0
                                    for wire in connection.Wires do
                                        for memcomp in wire.connections do
                                            if memcomp.item.Prefab.Identifier ~= "headspace_junctionbox_skill" then
                                                local MemoryComponent = memcomp.item.GetComponentString("MemoryComponent")
                                                electricaltotal = electricaltotal + tonumber(MemoryComponent.Value)
                                            end
                                        end
                                    end
                                    targetcharacter.Info.SetSkillLevel("electrical", tonumber(electricaltotal), false)
                                elseif connection.DefaultDisplayName == "Medical" then
                                    local medicaltotal = 0
                                    for wire in connection.Wires do
                                        for memcomp in wire.connections do
                                            if memcomp.item.Prefab.Identifier ~= "headspace_junctionbox_skill" then
                                                local MemoryComponent = memcomp.item.GetComponentString("MemoryComponent")
                                                medicaltotal = medicaltotal + tonumber(MemoryComponent.Value)
                                            end
                                        end
                                    end
                                    targetcharacter.Info.SetSkillLevel("medical", tonumber(medicaltotal), false)
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    function mysplit(inputstr, sep)
        if sep == nil then
            sep = "%s"
        end
        local t = {}
        for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
            table.insert(t, str)
        end
        return t
    end

end