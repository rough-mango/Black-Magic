

if CLIENT then
    local tomeequip = false
    local pageindex = 0
    local pages = {}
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
    local observecharacter = nil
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
    local running = false
    local cachedcoord = nil
    local spidercounter = 0
    local updatecounter = 0

    local frame = GUI.Frame(GUI.RectTransform(Vector2(1, 1)), nil)
    frame.CanBeFocused = false

    local menu_PageRight = GUI.Frame(GUI.RectTransform(Vector2(0.62, 0.9), frame.RectTransform, GUI.Anchor.TopCenter), nil)
    menu_PageRight.CanBeFocused = false
    menu_PageRight.Visible = false
    local menuContent_PageRight = GUI.Frame(GUI.RectTransform(Vector2(0.28, 0.45), menu_PageRight.RectTransform, GUI.Anchor.TopCenter))
    menuContent_PageRight.CanBeFocused = false
    menuContent_PageRight.RectTransform.AbsoluteOffset = Point(165,270)
    local menuList_PageRight = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_PageRight.RectTransform, GUI.Anchor.TopCenter))
    local pageRightImage = GUI.Image(GUI.RectTransform(Point(430, 430), menuContent_PageRight.RectTransform, GUI.Anchor.Center), nil, true)
    pageRightImage.CanBeFocused = false
    
    local menu_PageLeft = GUI.Frame(GUI.RectTransform(Vector2(0.62, 0.9), frame.RectTransform, GUI.Anchor.TopCenter), nil)
    menu_PageLeft.CanBeFocused = false
    menu_PageLeft.Visible = false
    local menuContent_PageLeft = GUI.Frame(GUI.RectTransform(Vector2(0.28, 0.45), menu_PageLeft.RectTransform, GUI.Anchor.TopCenter))
    menuContent_PageLeft.CanBeFocused = false
    menuContent_PageLeft.RectTransform.AbsoluteOffset = Point(-165,270)
    local menuList_PageLeft = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_PageLeft.RectTransform, GUI.Anchor.TopCenter))
    local pageLeftImage = GUI.Image(GUI.RectTransform(Point(430, 430), menuContent_PageLeft.RectTransform, GUI.Anchor.Center), nil, true)
    pageLeftImage.CanBeFocused = false

    local menu_FrontPage = GUI.Frame(GUI.RectTransform(Vector2(0.62, 0.9), frame.RectTransform, GUI.Anchor.TopCenter), nil)
    menu_FrontPage.CanBeFocused = false
    menu_FrontPage.Visible = false
    local menuContent_FrontPage = GUI.Frame(GUI.RectTransform(Vector2(0.28, 0.45), menu_FrontPage.RectTransform, GUI.Anchor.TopCenter))
    menuContent_FrontPage.CanBeFocused = false
    menuContent_FrontPage.RectTransform.AbsoluteOffset = Point(0,270)
    local menuList_FrontPage = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_FrontPage.RectTransform, GUI.Anchor.TopCenter))
    local pageFrontImage = GUI.Image(GUI.RectTransform(Point(430, 430), menuContent_FrontPage.RectTransform, GUI.Anchor.Center), nil, true)
    pageFrontImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_cover_outside.jpg")
    pageFrontImage.CanBeFocused = false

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

    local menu_observedistance = GUI.Frame(GUI.RectTransform(Vector2(0.2, 0.25), frame.RectTransform, GUI.Anchor.BottomRight), nil)
    menu_observedistance.CanBeFocused = false
    menu_observedistance.Visible = false
    menu_observedistance.RectTransform.AbsoluteOffset = Point(12, 72)
    local menuContent_observedistance = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.2), menu_observedistance.RectTransform, GUI.Anchor.BottomRight))
    menuContent_observedistance.CanBeFocused = false
    menuContent_observedistance.RectTransform.AbsoluteOffset = Point(300, 300)
    local menuList_observedistance = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_observedistance.RectTransform, GUI.Anchor.BottomRight))
    local observedistanceText = GUI.TextBlock(GUI.RectTransform(Vector2(1, 0.3), menuList_observedistance.Content.RectTransform), "Distance:", nil, GUI.Style.Font, GUI.Alignment.Center)
    local observedistanceNumber = GUI.TextBlock(GUI.RectTransform(Vector2(1, 0.7), menuList_observedistance.Content.RectTransform), "9999", nil, GUI.Style.LargeFont, GUI.Alignment.Center)

    local menu_dominus = GUI.Frame(GUI.RectTransform(Vector2(1, 1), frame.RectTransform, GUI.Anchor.TopLeft), nil)
    menu_dominus.CanBeFocused = true
    menu_dominus.Visible = false
    menu_dominus.Color = Color((255), (255), (255))
    local menuContent_dominus = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.2), menu_dominus.RectTransform, GUI.Anchor.Center))
    menuContent_dominus.CanBeFocused = true
    local menuList_dominus = GUI.ListBox(GUI.RectTransform(Vector2(0.99, 0.99), menuContent_dominus.RectTransform, GUI.Anchor.Center))

    local titletext = GUI.TextBlock(GUI.RectTransform(Vector2(1, 0.15), menuList_dominus.Content.RectTransform), "Rough Mango's mind", nil, GUI.Style.LargeFont, GUI.Alignment.Center)
    local closeButton = GUI.Button(GUI.RectTransform(Vector2(0.05, 0.25), menu_dominus.RectTransform, GUI.Anchor.Center), "Exit", GUI.Alignment.Center, "GUIButtonSmall")
    closeButton.RectTransform.AbsoluteOffset = Point(0, 90)
    closeButton.OnClicked = function ()
        menu_dominus.Visible = not menu_dominus.Visible
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',STOP'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
        Game.GameScreen.Cam.position = observecharacter.WorldPosition
    end
    local menuContent_dominus_body = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.62), menuContent_dominus.RectTransform, GUI.Anchor.CenterLeft))
    local menuList_dominus_body = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_dominus_body.RectTransform, GUI.Anchor.Center))
    local tickbox_arms = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_body.Content.RectTransform), "Arm Control")
    tickbox_arms.Selected = true
    tickbox_arms.OnSelected = function ()
        if tickbox_arms.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_ARMS_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_ARMS_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    local tickbox_legs = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_body.Content.RectTransform), "Leg Control")
    tickbox_legs.Selected = true
    tickbox_legs.OnSelected = function ()
        if tickbox_legs.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_LEGS_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_LEGS_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    local tickbox_sight = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_body.Content.RectTransform), "Sight Capability")
    tickbox_sight.Selected = true
    tickbox_sight.OnSelected = function ()
        if tickbox_sight.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_SIGHT_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_SIGHT_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    local tickbox_speech = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_body.Content.RectTransform), "Speech Capability")
    tickbox_speech.Selected = true
    tickbox_speech.OnSelected = function ()
        if tickbox_speech.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_SPEECH_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',BODY_SPEECH_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    menuContent_dominus_body.RectTransform.AbsoluteOffset = Point(20, 10)

    local menuContent_dominus_mind = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.58), menuContent_dominus.RectTransform, GUI.Anchor.Center))
    local menuList_dominus_mind = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_dominus_mind.RectTransform, GUI.Anchor.Center))
    local tickbox_pain = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_mind.Content.RectTransform), "Pain Receptors")
    tickbox_pain.Selected = true
    tickbox_pain.OnSelected = function ()
        if tickbox_pain.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_PAIN_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_PAIN_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    local tickbox_conscious = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_mind.Content.RectTransform), "Conscious")
    tickbox_conscious.Selected = true
    tickbox_conscious.OnSelected = function ()
        if tickbox_conscious.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_CONSCIOUS_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_CONSCIOUS_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    local tickbox_perception = GUI.TickBox(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_mind.Content.RectTransform), "Perception")
    tickbox_perception.Selected = true
    tickbox_perception.OnSelected = function ()
        if tickbox_perception.Selected == true then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_PERCEPTION_TRUE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        else
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_PERCEPTION_FALSE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end
    menuContent_dominus_mind.RectTransform.AbsoluteOffset = Point(0, 10)
    local dropDown = GUI.DropDown(GUI.RectTransform(Vector2(1, 0.17), menuList_dominus_mind.Content.RectTransform), "Friendly", 3, nil, false)
    dropDown.AddItem("Friendly", 0)
    dropDown.AddItem("Hostile", 1)
    dropDown.OnSelected = function (guiComponent, object)
        if object == 0 then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_TEAM_FRIENDLY'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        elseif object == 1 then
            local finalmessage = 'Dominus,' .. observetarget.Name .. ',MIND_TEAM_HOSTILE'
            local message = Networking.Start("spelleffect")
            message.WriteString(finalmessage)
            Networking.Send(message)
        end
    end

    local menuContent_dominus_skill = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.51), menuContent_dominus.RectTransform, GUI.Anchor.CenterRight))
    local menuList_dominus_skill = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_dominus_skill.RectTransform, GUI.Anchor.Center))
    menuContent_dominus_skill.RectTransform.AbsoluteOffset = Point(20, 10)

    local weaponskill = GUI.Button(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_skill.Content.RectTransform), "Weapons", GUI.Alignment.Center, "GUIButtonSmall")
    weaponskill.OnClicked = function ()
        local alreadyselected = false
        if weaponskill.Pulse == true then
            alreadyselected = true
        end
        resetbuttons()
        if alreadyselected == false then
            weaponskill.Pulse = true
            weaponskill.ExternalHighlight = true
        end
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',SKILL_WEAPONS'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
    end
    local helmskill = GUI.Button(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_skill.Content.RectTransform), "Helm", GUI.Alignment.Center, "GUIButtonSmall")
    helmskill.OnClicked = function ()
        local alreadyselected = false
        if helmskill.Pulse == true then
            alreadyselected = true
        end
        resetbuttons()
        if alreadyselected == false then
            helmskill.Pulse = true
            helmskill.ExternalHighlight = true
        end
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',SKILL_HELM'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
    end
    local mechanicsskill = GUI.Button(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_skill.Content.RectTransform), "Mechanics", GUI.Alignment.Center, "GUIButtonSmall")
    mechanicsskill.OnClicked = function ()
        local alreadyselected = false
        if mechanicsskill.Pulse == true then
            alreadyselected = true
        end
        resetbuttons()
        if alreadyselected == false then
            mechanicsskill.Pulse = true
            mechanicsskill.ExternalHighlight = true
        end
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',SKILL_MECHANICS'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
    end
    local electricalskill = GUI.Button(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_skill.Content.RectTransform), "Electrical", GUI.Alignment.Center, "GUIButtonSmall")
    electricalskill.OnClicked = function ()
        local alreadyselected = false
        if electricalskill.Pulse == true then
            alreadyselected = true
        end
        resetbuttons()
        if alreadyselected == false then
            electricalskill.Pulse = true
            electricalskill.ExternalHighlight = true
        end
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',SKILL_ELECTRICAL'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
    end
    local medicalskill = GUI.Button(GUI.RectTransform(Vector2(1, 0.2), menuList_dominus_skill.Content.RectTransform), "Medical", GUI.Alignment.Center, "GUIButtonSmall")
    medicalskill.OnClicked = function ()
        local alreadyselected = false
        if medicalskill.Pulse == true then
            alreadyselected = true
        end
        resetbuttons()
        if alreadyselected == false then
            medicalskill.Pulse = true
            medicalskill.ExternalHighlight = true
        end
        local finalmessage = 'Dominus,' .. observetarget.Name .. ',SKILL_MEDICAL'
        local message = Networking.Start("spelleffect")
        message.WriteString(finalmessage)
        Networking.Send(message)
    end

    function resetbuttons()
        weaponskill.Pulse = false
        weaponskill.ExternalHighlight = false
        helmskill.Pulse = false
        helmskill.ExternalHighlight = false
        mechanicsskill.Pulse = false
        mechanicsskill.ExternalHighlight = false
        electricalskill.Pulse = false
        electricalskill.ExternalHighlight = false
        medicalskill.Pulse = false
        medicalskill.ExternalHighlight = false
    end
    
    local menu_spiderstamina = GUI.Frame(GUI.RectTransform(Vector2(0.25, 0.1), frame.RectTransform, GUI.Anchor.BottomRight), nil)
    menu_spiderstamina.CanBeFocused = false
    menu_spiderstamina.Visible = false
    menu_spiderstamina.RectTransform.AbsoluteOffset = Point(85, 50)
    local menuContent_spiderstamina = GUI.Frame(GUI.RectTransform(Vector2(0.3, 0.2), menu_spiderstamina.RectTransform, GUI.Anchor.BottomRight))
    menuContent_spiderstamina.CanBeFocused = false
    menuContent_spiderstamina.RectTransform.AbsoluteOffset = Point(85, 50)
    local menuList_spiderstamina = GUI.ListBox(GUI.RectTransform(Vector2(1, 1), menuContent_spiderstamina.RectTransform, GUI.Anchor.BottomRight))
    local progressbar_spiderstamina = GUI.ProgressBar(GUI.RectTransform(Vector2(0.995, 1), menuList_spiderstamina.Content.RectTransform), 0, Color((52), (171), (235)), "GUIProgressBar", true)
    progressbar_spiderstamina.CanBeFocused = false

    progressbar_spiderstamina.BarSize = spidercounter/5

    Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
        frame.AddToGUIUpdateList()
    end)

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

        if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes) ~= nil then
            if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes).Prefab.Identifier == 'spidercloak' then
                if menu_spiderstamina.Visible == false then
                    menu_spiderstamina.Visible = not menu_spiderstamina.Visible
                end
                if spidercounter < 5 and running == false then
                    spidercounter = spidercounter + 0.005
                    progressbar_spiderstamina.BarSize = spidercounter/5
                elseif spidercounter > 5 then
                    spidercounter = 5
                    progressbar_spiderstamina.BarSize = spidercounter/5
                end
            elseif menu_spiderstamina.Visible == true then
                menu_spiderstamina.Visible = not menu_spiderstamina.Visible
            end
        elseif menu_spiderstamina.Visible == true then
            menu_spiderstamina.Visible = not menu_spiderstamina.Visible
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
                menu_PageRight.Visible = not menu_PageRight.Visible
                menu_PageLeft.Visible = not menu_PageLeft.Visible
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
                
                pages = {}
                local pagebuffer = {}
                table.insert(pagebuffer, {"magictome_cover_inside"}) 

                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Ignis") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_ignis"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Sagitta") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_sagitta"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Trickstus") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_trickstus"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Armis") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_armis"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Telorum") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_telorum"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Velo") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_velo"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Restituo") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_restituo"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Snarvindur") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_snarvindur"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Memento") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_memento"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Eurus") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_eurus"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Augere") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_augere"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end

                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Cantrips1") == 1 then
                    table.insert(pagebuffer, {"spellpage_basic_cantrips"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end

                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Cruciatus") == 1 then
                    table.insert(pagebuffer, {"spellpage_amon_crucio"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Obcillo") == 1 then
                    table.insert(pagebuffer, {"spellpage_amon_obcillo"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Nocere") == 1 then
                    table.insert(pagebuffer, {"spellpage_amon_nocere"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Divello") == 1 then
                    table.insert(pagebuffer, {"spellpage_amon_divello"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end

                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Observe") == 1 then
                    table.insert(pagebuffer, {"spellpage_illu_observe"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Hystericus") == 1 then
                    table.insert(pagebuffer, {"spellpage_illu_hystericus"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Simulacrum") == 1 then
                    table.insert(pagebuffer, {"spellpage_illu_simulacrum"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Dominus") == 1 then
                    table.insert(pagebuffer, {"spellpage_illu_dominus"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end

                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Percutiens") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_percutiens"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Manus Dei") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_manus"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Sanguine Restituo") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_sanguine"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Exemplum") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_exemplum"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Trabem Mortis") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_trabem"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end
                if observecharacter.Info.GetSavedStatValue(StatTypes.None, "spell_Nuclei Ruina") == 1 then
                    table.insert(pagebuffer, {"spellpage_godly_nuclei"}) 
                    if #pagebuffer == 2 then
                        table.insert(pages, pagebuffer) 
                        pagebuffer = {}
                    end
                end

                if #pagebuffer == 0 then
                    local spellpagetype = string.sub(pages[#pages][2][1], 1, 15)
                    if spellpagetype == 'spellpage_basic' then
                        table.insert(pagebuffer, {"spellpage_basic_back"}) 
                    elseif spellpagetype == 'spellpage_godly' then
                        table.insert(pagebuffer, {"spellpage_godly_back"}) 
                    elseif spellpagetype == 'spellpage_amon_' then
                        table.insert(pagebuffer, {"spellpage_amon_back"}) 
                    elseif spellpagetype == 'spellpage_illu_' then
                        table.insert(pagebuffer, {"spellpage_illu_back"}) 
                    end
                end
                table.insert(pagebuffer, {"magictome_back_inside"}) 
                table.insert(pages, pagebuffer) 
                pagebuffer = {}
                if pageindex ~= 0 and pageindex <= #pages then
                    menu_PageRight.Visible = not menu_PageRight.Visible
                    menu_PageLeft.Visible = not menu_PageLeft.Visible
                else
                    menu_FrontPage.Visible = not menu_FrontPage.Visible
                end

                if pages[pageindex] ~= nil then
                    reloadpages()
                end
                
                menu_tempo.Visible = not menu_tempo.Visible
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
            end

            if PlayerInput.KeyHit(Keys.R) then
                local yvalue_left = -menuContent_PageLeft.RectTransform.AbsoluteOffset.Y
                local yvalue_right = -menuContent_PageRight.RectTransform.AbsoluteOffset.Y
                menuContent_PageLeft.RectTransform.AbsoluteOffset = Point(menuContent_PageLeft.RectTransform.AbsoluteOffset.X,yvalue_left)
                menuContent_PageRight.RectTransform.AbsoluteOffset = Point(menuContent_PageRight.RectTransform.AbsoluteOffset.X,yvalue_right)
                menuContent_FrontPage.RectTransform.AbsoluteOffset = Point(menuContent_FrontPage.RectTransform.AbsoluteOffset.X,yvalue_right)
                Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                    frame.AddToGUIUpdateList()
                end)
            elseif PlayerInput.KeyHit(Keys.E) then
                if #pages >= pageindex then
                    pageindex = pageindex + 1
                    if pageindex > #pages then
                        print('backcover')
                        if menu_PageRight.Visible == true then
                            menu_PageRight.Visible = not menu_PageRight.Visible
                        end
                        if menu_PageLeft.Visible == true then
                            menu_PageLeft.Visible = not menu_PageLeft.Visible
                        end
                        menu_FrontPage.Visible = not menu_FrontPage.Visible
                        pageFrontImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_back_outside.jpg")
                        return
                    end
                    if menu_PageRight.Visible == false then
                        menu_PageRight.Visible = not menu_PageRight.Visible
                    end
                    if menu_PageLeft.Visible == false then
                        menu_PageLeft.Visible = not menu_PageLeft.Visible
                    end
                    if menu_FrontPage.Visible == true then
                        menu_FrontPage.Visible = not menu_FrontPage.Visible
                    end 
                    reloadpages()
                    print(pageindex)
                    print(pages[pageindex][1][1])
                    print(pages[pageindex][2][1])
                end
            elseif PlayerInput.KeyHit(Keys.Q) then
                if pageindex > 0 then
                    pageindex = pageindex - 1
                    if pageindex == 0 then
                        print('frontcover')
                        if menu_PageRight.Visible == true then
                            menu_PageRight.Visible = not menu_PageRight.Visible
                        end
                        if menu_PageLeft.Visible == true then
                            menu_PageLeft.Visible = not menu_PageLeft.Visible
                        end
                        menu_FrontPage.Visible = not menu_FrontPage.Visible
                        pageFrontImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_cover_outside.jpg")
                        return
                    end
                    if menu_PageRight.Visible == false then
                        menu_PageRight.Visible = not menu_PageRight.Visible
                    end
                    if menu_PageLeft.Visible == false then
                        menu_PageLeft.Visible = not menu_PageLeft.Visible
                    end
                    if menu_FrontPage.Visible == true then
                        menu_FrontPage.Visible = not menu_FrontPage.Visible
                    end 
                    reloadpages()
                    print(pageindex)
                    print(pages[pageindex][1][1])
                    print(pages[pageindex][2][1])
                end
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
                closestchar = ''
                local closestdist = 2
                for _, characters in pairs(Character.CharacterList) do
                    if characters.Name ~= Character.Controlled.Name and characters.CanHearCharacter(Character.Controlled) and characters.IsDead == false and characters.CharacterHealth.GetAfflictionStrength('slow', 'hystericuscooldown', true) == 0 then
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
                if observetarget.Group != "abyss" and observetarget.Group != "ancientalien" then
                    local maxtempo = ((math.floor(tonumber(observecharacter.GetSkillLevel('magic'))) * 1.5) - observecharacter.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                    if observecharacter.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                        maxtempo = maxtempo + 200
                    end
                    local distance = math.floor(math.sqrt((observetarget.WorldPosition.X - observecharacter.WorldPosition.X)^2 + (observetarget.WorldPosition.Y - observetarget.WorldPosition.Y)^2)/100) 
                    if maxtempo - distance < 0 then
                        local finalmessage = 'Dominus,' .. observetarget.Name .. ',TEMPOBREAK'
                        local message = Networking.Start("spelleffect")
                        message.WriteString(finalmessage)
                        Networking.Send(message)
                    else
                        local finalmessage = 'Dominus,' .. observetarget.Name .. ',START'
                        local message = Networking.Start("spelleffect")
                        message.WriteString(finalmessage)
                        Networking.Send(message)
                        uniquecast = true
                        dominusanimation = true

                        if string.sub(tostring(observetarget.Name), -1) == 's' then
                            titletext.Text = tostring(observetarget.Name) .. "' Mind"
                        else
                            titletext.Text = tostring(observetarget.Name) .. "'s Mind"
                        end
                        
                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominuslegs', true) == 0 then
                            tickbox_legs.Selected = true
                        else
                            tickbox_legs.Selected = false
                        end

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusblindness', true) == 0 then
                            tickbox_sight.Selected = true
                        else
                            tickbox_sight.Selected = false
                        end

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominussilenced', true) == 0 then
                            tickbox_speech.Selected = true
                        else
                            tickbox_speech.Selected = false
                        end

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominuspain', true) == 0 then
                            tickbox_pain.Selected = true
                        else
                            tickbox_pain.Selected = false
                        end

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusconscious', true) == 0 then
                            tickbox_conscious.Selected = true
                        else
                            tickbox_conscious.Selected = false
                        end

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusperception', true) == 0 then
                            tickbox_perception.Selected = true
                        else
                            tickbox_perception.Selected = false
                        end

                        weaponskill.Pulse = false
                        weaponskill.ExternalHighlight = false
                        helmskill.Pulse = false
                        helmskill.ExternalHighlight = false
                        mechanicsskill.Pulse = false
                        mechanicsskill.ExternalHighlight = false
                        electricalskill.Pulse = false
                        electricalskill.ExternalHighlight = false
                        medicalskill.Pulse = false
                        medicalskill.ExternalHighlight = false

                        if observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                            weaponskill.Pulse = true
                            weaponskill.ExternalHighlight = true
                        elseif observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                            helmskill.Pulse = true
                            helmskill.ExternalHighlight = true
                        elseif observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                            mechanicsskill.Pulse = true
                            mechanicsskill.ExternalHighlight = true
                        elseif observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                            electricalskill.Pulse = true
                            electricalskill.ExternalHighlight = true
                        elseif observetarget.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                            medicalskill.Pulse = true
                            medicalskill.ExternalHighlight = true
                        end

                        print('team: ' .. tostring(observetarget.TeamID))

                        if observetarget.TeamID == 1 then
                            dropDown.Text = "Friendly"
                            dropDown.Select(0)
                        else
                            -- TODO: not every non crewmember is team2 (bandits, outpost dwellers, creatures), make sure it aligns with their version of hostile
                            dropDown.Text = "Hostile"
                            dropDown.Select(1)
                        end
                    end
                else
                    local finalmessage = 'Dominus,' .. observetarget.Name .. ',TEMPOBREAK'
                    local message = Networking.Start("spelleffect")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                end
                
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
                    if characters.Name ~= Character.Controlled.Name and characters.CanHearCharacter(Character.Controlled) and characters.IsKnockedDown == true and characters.CharacterHealth.GetAfflictionStrength('slow', 'obcillocooldown', true) == 0 then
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
                    if characters.Name ~= Character.Controlled.Name and characters.CanHearCharacter(Character.Controlled) and characters.IsKnockedDown == true then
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
            elseif item2 == 'Observe' and PlayerInput.PrimaryMouseButtonHeld() and uniquecast == false and observing == false and tempobreak == false then
                local finalmessage = 'Observe,' .. Character.Controlled.Name .. ',START'
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
                uniquecast = true
                observing = true
                menu_observedistance.Visible = not menu_observedistance.Visible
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
            if menu_PageRight.Visible == true then
                menu_PageRight.Visible = not menu_PageRight.Visible
            end
            if menu_PageLeft.Visible == true then
                menu_PageLeft.Visible = not menu_PageLeft.Visible
            end
            if menu_FrontPage.Visible == true then
                menu_FrontPage.Visible = not menu_FrontPage.Visible
            end
            
            menu_tempo.Visible = not menu_tempo.Visible
            tomeequip = false
            Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                frame.AddToGUIUpdateList()
            end)
        end

        function reloadpages()
            if pages[pageindex][1][1] == 'magictome_cover_inside' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_cover_inside.jpg")
            elseif pages[pageindex][2][1] == 'magictome_cover_inside' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_cover_inside.jpg")
            end
            if pages[pageindex][1][1] == 'magictome_back_inside' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_back_inside.jpg")
            elseif pages[pageindex][2][1] == 'magictome_back_inside' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/magictome_back_inside.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_ignis' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_ignis.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_ignis' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_ignis.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_sagitta' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_sagitta.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_sagitta' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_sagitta.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_trickstus' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_trickstus.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_trickstus' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_trickstus.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_armis' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_armis.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_armis' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_armis.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_telorum' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_telorum.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_telorum' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_telorum.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_velo' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_velo.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_velo' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_velo.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_restituo' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_restituo.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_restituo' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_restituo.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_snarvindur' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_snarvindur.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_snarvindur' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_snarvindur.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_memento' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_memento.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_memento' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_memento.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_eurus' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_eurus.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_eurus' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_eurus.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_augere' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_augere.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_augere' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_augere.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_cantrips' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_cantrips.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_cantrips' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_cantrips.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_basic_back' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_back.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_basic_back' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_basic_back.jpg")
            end

            if pages[pageindex][1][1] == 'spellpage_amon_crucio' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_crucio.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_amon_crucio' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_crucio.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_amon_obcillo' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_obcillo.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_amon_obcillo' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_obcillo.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_amon_nocere' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_nocere.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_amon_nocere' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_nocere.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_amon_divello' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_divello.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_amon_divello' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_divello.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_amon_back' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_back.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_amon_back' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_amon_back.jpg")
            end

            if pages[pageindex][1][1] == 'spellpage_illu_observe' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_observe.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_illu_observe' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_observe.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_illu_hystericus' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_hystericus.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_illu_hystericus' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_hystericus.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_illu_simulacrum' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_simulacrum.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_illu_simulacrum' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_simulacrum.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_illu_dominus' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_dominus.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_illu_dominus' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_dominus.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_illu_back' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_back.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_illu_back' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_illu_back.jpg")
            end

            if pages[pageindex][1][1] == 'spellpage_godly_percutiens' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_percutiens.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_percutiens' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_percutiens.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_manus' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_manus.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_manus' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_manus.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_sanguine' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_sanguine.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_sanguine' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_sanguine.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_exemplum' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_exemplum.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_exemplum' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_exemplum.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_trabem' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_trabem.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_trabem' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_trabem.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_nuclei' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_nuclei.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_nuclei' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_nuclei.jpg")
            end
            if pages[pageindex][1][1] == 'spellpage_godly_back' then
                pageLeftImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_back.jpg")
            elseif pages[pageindex][2][1] == 'spellpage_godly_back' then
                pageRightImage.Sprite = Sprite("C:/Program Files (x86)/Steam/steamapps/common/Barotrauma/LocalMods/BlackMagic/sprites/spellpages/spellpage_godly_back.jpg")
            end
        end

        function castspell()
            local message = Networking.Start("spellcast")
            message.WriteString("CAST")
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

            local targetcharaposX = observetarget.WorldPosition.X
            local targetcharaposY = observetarget.WorldPosition.Y
            local controlledcharacterposX = observecharacter.WorldPosition.X
            local controlledcharacterposY = observecharacter.WorldPosition.Y
            local distance = math.floor(math.sqrt((targetcharaposX - controlledcharacterposX)^2 + (targetcharaposY - controlledcharacterposY)^2)/100)

            observedistanceNumber.Text = tostring(distance)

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
            menu_observedistance.Visible = not menu_observedistance.Visible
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
                            menu_dominus.Visible = not menu_dominus.Visible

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

    Hook.Add("think", "cloakfunction", function ()
        if observecharacter == nil then return end
        if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes) ~= nil then
            if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes).Prefab.Identifier == 'spidercloak' then
                local oldrunning = running
                running = false
                if PlayerInput.KeyDown(Keys.LeftShift) and PlayerInput.KeyDown(Keys.LeftControl) then
                    running = true
                end
                if running ~= oldrunning then
                    local finalmessage = observecharacter.ID ..  ',' .. tostring(running)
                    local message = Networking.Start("spidercloakmovementchecker")
                    message.WriteString(finalmessage)
                    Networking.Send(message)
                    if running == false then
                        cachedcoord = nil
                        local message = Networking.Start("spidercloakteleporter")
                        message.WriteString(Game.GameScreen.Cam.TargetPos.X .. "," .. Game.GameScreen.Cam.TargetPos.Y)
                        Networking.Send(message)
                        progressbar_spiderstamina.BarSize = spidercounter/5
                        Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                            frame.AddToGUIUpdateList()
                        end)
                    end

                end
                if PlayerInput.PrimaryMouseButtonClicked() and running == true and spidercounter >= 1 then
                    local spidercloakcursorpos = Submarine.GetRelativeSimPositionFromWorldPosition(observecharacter.CursorWorldPosition, observecharacter.Submarine, observecharacter.Submarine)
                    local message = Networking.Start("spidercloakcoords")
                    message.WriteString(observecharacter.CursorWorldPosition.X .. "," .. observecharacter.CursorWorldPosition.Y)
                    Networking.Send(message)
                end
            end
        end
        
    end)

    Networking.Receive("spidercloakcacher", function(message)
        local cleanmessage = message.ReadString()


        for _, item in pairs(Item.ItemList) do
            if tostring(item.ID) == cleanmessage then
                if cachedcoord == nil then
                    cachedcoord = item
                    print(cachedcoord)
                elseif observecharacter.CanSeeTarget(item, cachedcoord, false, false) then
                    cachedcoord = item
                    print(cachedcoord)
                    if spidercounter >= 1 then
                        spidercounter = spidercounter - 1
                    else
                        spidercounter = 0
                    end
                    progressbar_spiderstamina.BarSize = spidercounter/5
                    Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                        frame.AddToGUIUpdateList()
                    end)
                end
            end
        end
    end)

    Hook.Patch(
        "Barotrauma.Character",
        "UpdateControlled",
        {"System.Single", "Barotrauma.Camera"},
        function(instance, ptable)
            if observecharacter == nil then return end
            if instance ~= observecharacter then
                return
            end
            if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes) == nil then return end
            local lightManagerType = LuaUserData.CreateStatic("Barotrauma.Lights.LightManager")

            if observecharacter.Inventory.GetItemInLimbSlot(InvSlotType.InnerClothes).Prefab.Identifier ~= 'spidercloak' then
                return
            end

            if cachedcoord ~= nil then
                lightManagerType.ViewTarget = cachedcoord
            end
        end,
        Hook.HookMethodType.After
    )

    Networking.Receive("eurusantispam", function(message)
        local cleanmessage = message.ReadString()

        if cleanmessage == "eurus" then
            inflight = true
        end
    end)

    Hook.Add("think", "enrageanimator", function ()
        if observecharacter ~= nil then
            if observecharacter.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeanimation', true) > 0 then
                Game.GameScreen.Cam.position = observecharacter.WorldPosition
            end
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

    Hook.Add("chatMessage", "riftfunction", function (message, sender)
        if sender == nil then return end
        if sender.Character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand) == nil then return end
        local item = sender.Character.Inventory.GetItemInLimbSlot(InvSlotType.RightHand).Name
        if item == 'Rift Gem' then
            if string.find(message, "Gemma Fissurae, per te cursum dirigo et iter suscipere cupio ad", 1, true) then
                local destination = string.sub(message, 64)
                destination = destination:gsub("%W", "") 
                local finalmessage = 'Rift,' .. sender.Character.Name .. ',' .. string.lower(destination)
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
            else
                local finalmessage = 'Rift,' .. sender.Character.Name .. ',' .. "BACKFIRE"
                local message = Networking.Start("spelleffect")
                message.WriteString(finalmessage)
                Networking.Send(message)
            end
        end
    end)

    Networking.Receive("tempobarupdater", function(message)
        local maxtempo = ((math.floor(tonumber(observecharacter.GetSkillLevel('magic'))) * 1.5) - observecharacter.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
        if observecharacter.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
            maxtempo = maxtempo + 200
        end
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

    Hook.Add("roundEnd", "reset stuff client", function ()
        if tomeequip == true then
            menu_PageRight.Visible = not menu_PageRight.Visible
            menu_PageLeft.Visible = not menu_PageLeft.Visible
            menu_tempo.Visible = not menu_tempo.Visible
            tomeequip = false
            Hook.Patch("Barotrauma.GameScreen", "AddToGUIUpdateList", function()
                frame.AddToGUIUpdateList()
            end)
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
    local learntsomethingPrefab = AfflictionPrefab.Prefabs["learntsomething"]

    local ignisPrefab = ItemPrefab.GetItemPrefab("ignis")
    local sagittaPrefab = ItemPrefab.GetItemPrefab("sagitta")
    local sagittaspearPrefab = ItemPrefab.GetItemPrefab("sagittaspear")
    local trickstusPrefab = ItemPrefab.GetItemPrefab("trickstus")
    local trickstusafflictionPrefab = AfflictionPrefab.Prefabs["mindfog"]
    local restituoPrefab = ItemPrefab.GetItemPrefab("restituo")
    local mementoPrefab = ItemPrefab.GetItemPrefab("memento")
    local mementoenhancedPrefab = ItemPrefab.GetItemPrefab("memento_enhanced")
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
    local obcillocooldownPrefab = AfflictionPrefab.Prefabs["obcillocooldown"]
    local nocerePrefab = ItemPrefab.GetItemPrefab("nocere")
    local stranglePrefab = AfflictionPrefab.Prefabs["strangle"]
    local divelloPrefab = ItemPrefab.GetItemPrefab("divello")
    local divelloslashPrefab = ItemPrefab.GetItemPrefab("divelloslash")
    local divello_limbcutPrefab = AfflictionPrefab.Prefabs["divello_limbcut"]
    local enragedPrefab = AfflictionPrefab.Prefabs["amon_enragedmodeaffliction"]
    local enragedanimPrefab = AfflictionPrefab.Prefabs["amon_enragedmodeanimation"]
    local enragedscreamPrefab = AfflictionPrefab.Prefabs["amon_enragedmodescream"]

    local philostonestatPrefab = AfflictionPrefab.Prefabs["philostonestat"]
    local gatePrefab = ItemPrefab.GetItemPrefab("gatespell")
    local riftgemresponsePrefab = AfflictionPrefab.Prefabs["riftgemresponse"]
    local activegate = {}
    local rushmodePrefab = AfflictionPrefab.Prefabs["rushmode"]
    local spidercoordPrefab = ItemPrefab.GetItemPrefab("spidercoord")
    local spiderteleportPrefab = AfflictionPrefab.Prefabs["spiderteleport"]
    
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
    local hystericuscooldownPrefab = AfflictionPrefab.Prefabs["hystericuscooldown"]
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
    local dominusskill_weaponsPrefab = AfflictionPrefab.Prefabs["dominusskill_weapons"]
    local dominusskill_helmPrefab = AfflictionPrefab.Prefabs["dominusskill_helm"]
    local dominusskill_mechanicsPrefab = AfflictionPrefab.Prefabs["dominusskill_mechanics"]
    local dominusskill_electricalPrefab = AfflictionPrefab.Prefabs["dominusskill_electrical"]
    local dominusskill_medicalPrefab = AfflictionPrefab.Prefabs["dominusskill_medical"]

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
        ESSEENNENWS = "Velo",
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
        NNWSWNNEEESENNWNWWSE = "Sanguine Restituo",
        NWWNENWWNENEESEESS = "Exemplum",
        NEENESENNWWNWSWSWNNNENNWNEEESE = "Trabem Mortis",
        NNESENNWWSWNNWNEES = "Nuclei Ruina",

        SESW = "Cruciatus",
        SWSEEN = "Obcillo",
        SSENESW = "Nocere",
        SEESWSWN = "Divello",

        SSE = "Observe",
        SWSEE = "Hystericus",
        SESENES = "Simulacrum",
        SSWSEENENW = "Dominus",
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

    --for key, value in pairs(spells) do
        --print(key, value)
    --end 

    local talentspellunlockerticks = 0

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
    local dominus_users = {}
    local dominus_ticks = 0

    local bloodlineticks = 0
    local bloodline_menacinglevitate = {}

    local philoticks = 0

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
                        local maxtempo = ((math.floor(tonumber(character.GetSkillLevel('magic'))) * 1.5) - character.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                        if character.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                            maxtempo = maxtempo + 200
                        end
                        if tempo[key] >= maxtempo then
                            local reckless = character.HasTalent('amon_reckless') 
                            tempo[key] = maxtempo * 0.7
                            if reckless == false then
                                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                            end
                            character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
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
                    if recievedspell == key and character.Info.GetSavedStatValue(StatTypes.None, "spell_" .. value) == 1 then
                        local neuroplasticity = character.HasTalent('neuroplasticity')
                        print(value)
                        local spelltype = recievedspell:sub(1, 1)
                        if spelltype == 'W' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.02, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.01, false)
                            end
                        elseif spelltype == 'E' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.1, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.05, false)
                            end
                        elseif spelltype == 'S' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.2, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.1, false)
                            end
                        elseif spelltype == 'N' then
                            if neuroplasticity then
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.5, false)
                            else
                                character.Info.SetSkillLevel('magic', tonumber(character.Info.Job.GetSkillLevel('magic')) + 0.25, false)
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
                                Entity.Spawner.AddItemToSpawnQueue(divelloslashPrefab, item.OwnInventory, nil, nil, function(item2)

                                end)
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
                            local masterofthecraft = character.HasTalent("illusionist_masterofthecraft")
                            if masterofthecraft then
                                Entity.Spawner.AddItemToSpawnQueue(mementoenhancedPrefab, character.Inventory, nil, nil, function(item)
                                    local retrieved = {}
                                    local savevaluelist = ''
                                    local savesteamid = ''
                                    local retreivedmemories = ''

                                    for key, value in pairs(memories) do
                                        if key == character.Name then
                                            retreivedmemories = value
                                        end
                                    end

                                    local f = assert(io.open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', "rb"))
                                    local content = f:read("*all")
                                    f:close()

                                    for line in string.gmatch(content, "[^\r\n]+") do
                                        for steamid in string.gmatch(line, "[^:]+") do
                                            if steamid == tostring(Util.FindClientCharacter(character).SteamID) then
                                                savesteamid = tostring(steamid)
                                                for values in string.gmatch(line, "[^:]+") do
                                                    if values ~= tostring(Util.FindClientCharacter(character).SteamID) then
                                                        savevaluelist = tostring(values)
                                                        for identifiers in string.gmatch(values, "([^,]+)") do
                                                            table.insert(retrieved, identifiers)
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end

                                    local finalstring = savesteamid .. ':' .. savevaluelist .. '\n'

                                    local findandreplacestring = string.gsub(content, finalstring, "")

                                    File.Write('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', findandreplacestring)

                                    for index, value in ipairs(retrieved) do
                                        Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(value), item.OwnInventory, nil, nil, function(item2)

                                        end)
                                    end
                                end)
                            else
                                Entity.Spawner.AddItemToSpawnQueue(mementoPrefab, character.Inventory, nil, nil, function(item)
                                    local retrieved = {}
                                    local savevaluelist = ''
                                    local savesteamid = ''
                                    local retreivedmemories = ''

                                    for key, value in pairs(memories) do
                                        if key == character.Name then
                                            retreivedmemories = value
                                        end
                                    end

                                    local f = assert(io.open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', "rb"))
                                    local content = f:read("*all")
                                    f:close()

                                    for line in string.gmatch(content, "[^\r\n]+") do
                                        for steamid in string.gmatch(line, "[^:]+") do
                                            if steamid == tostring(Util.FindClientCharacter(character).SteamID) then
                                                savesteamid = tostring(steamid)
                                                for values in string.gmatch(line, "[^:]+") do
                                                    if values ~= tostring(Util.FindClientCharacter(character).SteamID) then
                                                        savevaluelist = tostring(values)
                                                        for identifiers in string.gmatch(values, "([^,]+)") do
                                                            table.insert(retrieved, identifiers)
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end

                                    local finalstring = savesteamid .. ':' .. savevaluelist .. '\n'

                                    local findandreplacestring = string.gsub(content, finalstring, "")

                                    File.Write('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', findandreplacestring)

                                    for index, value in ipairs(retrieved) do
                                        Entity.Spawner.AddItemToSpawnQueue(ItemPrefab.GetItemPrefab(value), item.OwnInventory, nil, nil, function(item2)

                                        end)
                                    end
                                end)
                            end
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

                    if character.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                        safe = true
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
                                if tempo[characters.Name] ~= nil then
                                    tempo[characters.Name] = tempo[characters.Name] + 4
                                else
                                    tempo[characters.Name] = 4
                                end
                            end
                            local maxtempo = ((math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) - characters.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                            if characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                                maxtempo = maxtempo + 200
                            end
                            if tempo[characters.Name] >= maxtempo then
                                local reckless = characters.HasTalent('amon_reckless') 
                                tempo[characters.Name] = maxtempo * 0.7
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                                if reckless == false then
                                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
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
                            local maxtempo = ((math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) - characters.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                            if characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                                maxtempo = maxtempo + 200
                            end
                            if tempo[characters.Name] >= maxtempo then
                                local reckless = characters.HasTalent('amon_reckless') 
                                tempo[characters.Name] = maxtempo * 0.7
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                                if reckless == false then
                                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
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
                        local maxtempo = ((math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) - characters.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                        if characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                            maxtempo = maxtempo + 200
                        end
                        if tempo[characters.Name] >= maxtempo then
                            tempo[characters.Name] = maxtempo * 0.7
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
        -- TODO: cache sacrifices so if the round ends it goes back to the amount you had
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

    Hook.Add("think", "relic_philo", function ()
        philoticks = philoticks + 1
        if philoticks < 50 then return end
        philoticks = 0
        for _, characters in pairs(Character.CharacterList) do
            if characters.IsHumanoid == true then
                if characters.Inventory.FindItemByIdentifier("philostone", false) ~= nil and characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) == 0 then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), philostonestatPrefab.Instantiate(1))
                    print('given')
                elseif characters.Inventory.FindItemByIdentifier("philostone", false) == nil and characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), philostonestatPrefab.Instantiate(3))
                    print('taken')
                end
            end
        end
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
            local masterofthecraft = client.Character.HasTalent("illusionist_masterofthecraft")
            if masterofthecraft then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(20))
            else
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), trickstusafflictionPrefab.Instantiate(10))
            end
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

        elseif spell == 'Obcillo' then
            if optional_cmd == "START" then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(1))
                if client.Character.CharacterHealth.GetAfflictionStrength('slow', 'amon_enragedmodeaffliction', true) > 0 then
                    obcillo_victims_enhanced[target.Name] = target.SimPosition
                else
                    obcillo_victims[target.Name] = target.SimPosition
                end
            else
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocontrolPrefab.Instantiate(3))
                obcillo_victims[target.Name] = nil
                obcillo_victims_enhanced[target.Name] = nil
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), obcillocooldownPrefab.Instantiate(5))
                if optional_cmd == "LEFT" then
                    target.AnimController.MainLimb.body.ApplyForce(Vector2(-1,0) * 5000)
                elseif optional_cmd == "RIGHT" then
                    target.AnimController.MainLimb.body.ApplyForce(Vector2(1,0) * 5000)
                elseif optional_cmd == "UP" then
                    target.AnimController.MainLimb.body.ApplyForce(Vector2(0,1) * 5000)
                elseif optional_cmd == "DOWN" then
                    target.AnimController.MainLimb.body.ApplyForce(Vector2(0,-1) * 5000)
                end
            end

        elseif spell == 'Nocere' and optional_cmd == "START" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stunPrefab.Instantiate(15))
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stranglePrefab.Instantiate(1))
            nocere_victims[client.Character.Name] = target.Name
        elseif spell == 'Nocere' and optional_cmd == "STOP" then
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), stranglePrefab.Instantiate(3))
            nocere_victims[client.Character.Name] = nil
        
        elseif spell == 'Observe' and optional_cmd == "START" then
            print('observe start')
            client.SetClientCharacter(nil)
            observer[client.SteamID] = target.Name

        elseif spell == 'Observe' and optional_cmd == "STOP" then
            print('observe stop')
            client.SetClientCharacter(target)
            observer[client.SteamID] = nil

        elseif spell == 'Hystericus' then
            -- TODO: per character cooldown so you cant spam it
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), hystericusv1Prefab.Instantiate(6.05))
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Torso), hystericuscooldownPrefab.Instantiate(10))
        elseif spell == 'Simulacrum' then
            local illusion = Character.Create("illusion_chimera", target.WorldPosition, "Robert", nil, 0, false, true)
            illusion.AIController.SelectTarget(target.AiTarget, 1000.0)
            target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), simulacrumafflictionPrefab.Instantiate(20))
            simulacrum_victims[illusion.ID] = target.ID
        elseif spell == 'Dominus' then 
            if optional_cmd == 'START' then
                dominus_users[client.SteamID] = client.Character.ID
                if target.TeamID != CharacterTeamType.Team1 then
                    local distance = math.floor(math.sqrt((target.WorldPosition.X - client.Character.WorldPosition.X)^2 + (target.WorldPosition.Y - client.Character.WorldPosition.Y)^2)/100)
                    if client.Character.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost") == 0 then
                        client.Character.Info.ChangeSavedStatValue(StatTypes.None, distance, "dominus_tempocost", true, 999, true)
                    else
                        client.Character.Info.ChangeSavedStatValue(StatTypes.None, distance, "dominus_tempocost", false)
                    end
                end
                client.SetClientCharacter(nil)
            elseif optional_cmd == 'STOP' then
                for _, characters in pairs(Character.CharacterList) do
                    if dominus_users[client.SteamID] == characters.ID then
                        client.SetClientCharacter(characters)
                        dominus_users[client.SteamID] = nil
                    end
                end
            elseif optional_cmd == 'TEMPOBREAK' then
                local maxtempo = ((math.floor(tonumber(client.Character.GetSkillLevel('magic'))) * 1.5) - client.Character.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                if client.Character.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                    maxtempo = maxtempo + 200
                end
                local reckless = client.Character.HasTalent('amon_reckless') 
                tempo[client.Character.Name] = maxtempo * 0.7
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                if reckless == false then
                    client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                end
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
                client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), tempobreakPrefab.Instantiate(10))

            elseif optional_cmd == 'BODY_ARMS_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusarmsPrefab.Instantiate(3))
            elseif optional_cmd == 'BODY_ARMS_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusarmsPrefab.Instantiate(1))
            elseif optional_cmd == 'BODY_LEGS_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominuslegsPrefab.Instantiate(3))
            elseif optional_cmd == 'BODY_LEGS_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominuslegsPrefab.Instantiate(1))
            elseif optional_cmd == 'BODY_SIGHT_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusblindnessPrefab.Instantiate(3))
            elseif optional_cmd == 'BODY_SIGHT_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusblindnessPrefab.Instantiate(1))
            elseif optional_cmd == 'BODY_SPEECH_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominussilencedPrefab.Instantiate(3))
            elseif optional_cmd == 'BODY_SPEECH_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominussilencedPrefab.Instantiate(1))

            elseif optional_cmd == 'MIND_PAIN_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominuspainPrefab.Instantiate(3))
            elseif optional_cmd == 'MIND_PAIN_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominuspainPrefab.Instantiate(1))
            elseif optional_cmd == 'MIND_CONSCIOUS_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusconsciousPrefab.Instantiate(3))
            elseif optional_cmd == 'MIND_CONSCIOUS_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusconsciousPrefab.Instantiate(1))
            elseif optional_cmd == 'MIND_PERCEPTION_TRUE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusperceptionPrefab.Instantiate(3))
            elseif optional_cmd == 'MIND_PERCEPTION_FALSE' then
                target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusperceptionPrefab.Instantiate(1))
            elseif optional_cmd == 'MIND_TEAM_FRIENDLY' then
                RemoveTeamChange(target, "mindcontrol_hostile")
                SetTeamChange(target, CharacterTeamType.Team1, "mindcontrol_friendly", true)
            elseif optional_cmd == 'MIND_TEAM_HOSTILE' then
                RemoveTeamChange(target, "mindcontrol_friendly")
                SetTeamChange(target, CharacterTeamType.None, "mindcontrol_hostile", true)
            elseif optional_cmd == 'SKILL_WEAPONS' then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(3))
                else
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(1))
                end

                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(3))
                end
            elseif optional_cmd == 'SKILL_HELM' then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(3))
                else
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(1))
                end
                
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(3))
                end
            elseif optional_cmd == 'SKILL_MECHANICS' then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(3))
                else
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(1))
                end
                
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(3))
                end
            elseif optional_cmd == 'SKILL_ELECTRICAL' then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(3))
                else
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(1))
                end
                
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(3))
                end
            elseif optional_cmd == 'SKILL_ELECTRICAL' then
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_medical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(3))
                else
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_medicalPrefab.Instantiate(1))
                end
                
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_weapons', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_weaponsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_helm', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_helmPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_mechanics', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_mechanicsPrefab.Instantiate(3))
                end
                if target.CharacterHealth.GetAfflictionStrength('slow', 'dominusskill_electrical', true) > 0 then
                    target.CharacterHealth.ApplyAffliction(target.AnimController.GetLimb(LimbType.Head), dominusskill_electricalPrefab.Instantiate(3))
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

        elseif spell == 'Rift' then
            -- Gemma Fissurae, per te cursum dirigo et iter suscipere cupio ad
            client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Head), riftgemresponsePrefab.Instantiate(1))
            print('recieved rift')
            print(optional_cmd)
            local wreck = false
            local beacon = false
            local enemy = false
            local targetroom = nil
            if string.sub(optional_cmd, 1,5) == 'wreck' then
                wreck = true
            elseif string.sub(optional_cmd, 1,6) == 'beacon' then
                beacon = true
            elseif string.sub(optional_cmd, 1,5) == 'enemy' then
                enemy = true
            end

            for room in Hull.HullList do
                if wreck == false and beacon == false and enemy == false then
                    if string.find(string.lower(room.RoomName), optional_cmd, 1, true) then
                        if room.Submarine == Submarine.MainSub then
                            print(room.WorldPosition)
                            targetroom = room
                            break
                        end
                    end
                elseif wreck == true then
                    if room.Submarine.Info.IsWreck == true then
                        print(room.WorldPosition)
                        targetroom = room
                        break
                    end
                elseif beacon == true then
                    if room.Submarine.Info.IsBeacon == true then
                        print(room.WorldPosition)
                        targetroom = room
                        break
                    end
                elseif enemy == true then
                    if string.find(string.lower(room.RoomName), string.sub(optional_cmd, 6), 1, true) then
                        if room.Submarine.Info.IsEnemySubmarine == true then
                            print(room.WorldPosition)
                            targetroom = room
                            break
                        end
                    end
                end
            end

            if string.sub(optional_cmd, 1,5) == 'abyss' then
                targetroom = "abyss"
            elseif string.sub(optional_cmd, 1,8) == 'BACKFIRE' then
                -- maybe this is too evil

                --targetroom = "abyss"
            end

            if targetroom != nil then
                Entity.Spawner.AddItemToSpawnQueue(gatePrefab, client.Character.WorldPosition, nil, nil, function(item)
                    activegate[item] = targetroom
                end)
            end
        end

        function delayedHystericus()
            local dx = v1.x - v2.x
            local dy = v1.y - v2.y
            return math.sqrt(dx * dx + dy * dy)
        end

    end)

    Hook.Add("think", "relichook", function ()
        for _, item in pairs(Item.ItemList) do
            if item.Prefab.Identifier == 'gatespell' then
                for _, characters in pairs(Character.CharacterList) do
                    local targetcharaposX = characters.WorldPosition.X
                    local targetcharaposY = characters.WorldPosition.Y
                    local gateposX = item.WorldPosition.X
                    local gateposY = item.WorldPosition.Y
                    local distance = math.floor(math.sqrt((targetcharaposX - gateposX)^2 + (targetcharaposY - gateposY)^2)/100)
                    if distance == 0 then
                        for room in Hull.HullList do
                            if activegate[item] == room then
                                if item.Condition < 75 then
                                    characters.TeleportTo(room.WorldPosition)
                                end
                            end
                        end
                        if activegate[item] == "abyss" then
                            if item.Condition < 75 then
                                local abyssrect = Game.GameSession.Level.AbyssArea
                                local abysscoord = Vector2(abyssrect.Center.X, abyssrect.Center.Y)
                                characters.TeleportTo(abysscoord)
                            end
                        end
                    end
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

    Hook.Add("think", "talentspellunlocker", function ()
        talentspellunlockerticks = talentspellunlockerticks + 1
        if talentspellunlockerticks < 100 then return end
        talentspellunlockerticks = 0

        for _, characters in pairs(Character.CharacterList) do
            if characters.IsHumanoid and characters.IsPlayer == true then
                if characters.HasTalent("amon_reckless") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Cruciatus") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Cruciatus", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("amon_selfsufficient") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Obcillo") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Obcillo", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("amon_nightlord") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Nocere") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Nocere", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("amon_jovianbloodline") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Divello") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Divello", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))

                elseif characters.HasTalent("illusionist_masterofthecraft") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Observe") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Observe", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("illusionist_strongmind") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Hystericus") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Hystericus", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("illusionist_forgettable") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Simulacrum") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Simulacrum", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
                elseif characters.HasTalent("illusionist_mindsoothe") and characters.Info.GetSavedStatValue(StatTypes.None, "spell_Dominus") == 0 then
                    characters.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Dominus", true, 1, true)
                    characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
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
                        local maxtempo = ((math.floor(tonumber(characters.GetSkillLevel('magic'))) * 1.5) - characters.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                        if characters.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                            maxtempo = maxtempo + 200
                        end
                        if tempo[characters.Name] >= maxtempo then
                            local reckless = characters.HasTalent('amon_reckless') 
                            tempo[characters.Name] = maxtempo * 0.7
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), manashieldPrefab.Instantiate(3))
                            if reckless == false then
                                characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                            end
                            characters.CharacterHealth.ApplyAffliction(characters.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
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

    Networking.Receive("spidercloakmovementchecker", function(message, client)
        local recieved = message.ReadString()
        local target = ''
        local spiderrun = false
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                for _, characters in pairs(Character.CharacterList) do
                    if tostring(characters.ID) == value then
                        target = characters
                    end
                end
            elseif index == 2 then
                spiderrun = value
            end
        end
        print(spiderrun)

        if spiderrun == 'true' then
            --client.SetClientCharacter(nil)
            local itemcoord = nil
            Entity.Spawner.AddItemToSpawnQueue(spidercoordPrefab, client.Character.WorldPosition, nil, nil, function(item)
                if item == nil then return end

                item.AddTag(tostring(client.Character.ID))

                Timer.Wait(function()
                    local message = Networking.Start("spidercloakcacher")
                    message.WriteString(tostring(item.ID))

                    Networking.Send(message, client.Connection)
                end, 100)

                print('test')
            end)
            print("coord spawned")
        elseif spiderrun == 'false' then
            for _, item in pairs(Item.ItemList) do
                if item.HasTag(tostring(client.Character.ID)) then
                    Entity.Spawner.AddEntityToRemoveQueue(item)
                    item.Remove()
                    print("coord removed")
                end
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
                            local maxtempo = ((math.floor(tonumber(magicman.GetSkillLevel('magic'))) * 1.5) - magicman.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost"))
                            if magicman.CharacterHealth.GetAfflictionStrength('slow', 'philostonestat', true) > 0 then
                                maxtempo = maxtempo + 200
                            end
                            if tempo[magicman.Name] >= maxtempo then
                                local reckless = magicman.HasTalent('amon_reckless') 
                                tempo[magicman.Name] = maxtempo * 0.7
                                if reckless == false then
                                    magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), bleedingPrefab.Instantiate(85))
                                end
                                magicman.CharacterHealth.ApplyAffliction(magicman.AnimController.GetLimb(LimbType.Head), internaldamagePrefab.Instantiate(20))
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

    Hook.Add("think", "divellospell", function ()
        for _, character in pairs(Character.CharacterList) do
            if character.CharacterHealth.GetAfflictionStrength('slow', 'divello_limbcut', true) == 1 then
                local amputation_ra = false
                local amputation_la = false
                local amputation_rl = false
                local amputation_ll = false
                for affliction in character.CharacterHealth.GetAllAfflictions() do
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
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(1))
                        break
                    elseif limbtoamputate == "divelloamputationrl" and amputation_rl == false then
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(1))
                        break
                    elseif limbtoamputate == "divelloamputationla" and amputation_la == false then
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(1))
                        break
                    elseif limbtoamputate == "divelloamputationra" and amputation_ra == false then
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs[tostring(limbtoamputate)].Instantiate(1))
                        break
                    elseif amputation_ra == true and amputation_la == true and amputation_rl == true and amputation_ll == true then
                        character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), AfflictionPrefab.Prefabs["gate_ta_h"].Instantiate(0.1))
                        break
                    end
                end
                character.CharacterHealth.ApplyAffliction(character.AnimController.GetLimb(LimbType.LeftArm), divello_limbcutPrefab.Instantiate(3))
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

    Networking.Receive("spidercloakcoords", function(message, client)
        local recieved = message.ReadString()
        local cursorposX = nil
        local cursorposY = nil
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                cursorposX = value
            elseif index == 2 then
                cursorposY = value
            end
        end

        local cursorpos = Vector2(tonumber(cursorposX), tonumber(cursorposY))

        for _, item in pairs(Item.ItemList) do
            if item.HasTag(tostring(client.Character.ID)) then
                Entity.Spawner.AddEntityToRemoveQueue(item)
                item.Remove()
                Entity.Spawner.AddItemToSpawnQueue(spidercoordPrefab, cursorpos, nil, nil, function(item2)
                    if item2 == nil then return end

                    item2.AddTag(tostring(client.Character.ID))

                    Timer.Wait(function()
                        local message = Networking.Start("spidercloakcacher")
                        message.WriteString(tostring(item.ID))

                        Networking.Send(message, client.Connection)
                    end, 100)
                    print('test')
                end)
                break
            end
        end
    end)

    Networking.Receive("spidercloakteleporter", function(message, client)
        local recieved = message.ReadString()
        local teleposX = nil
        local teleposY = nil
        local result = {}
        for item in string.gmatch(recieved, "([^,]+)") do
            table.insert(result, item)
        end

        for index, value in ipairs(result) do
            if index == 1 then
                teleposX = value
            elseif index == 2 then
                teleposY = value
            end
        end

        local telepos = Vector2(tonumber(teleposX), tonumber(teleposY))

        client.Character.TeleportTo(telepos)

        client.Character.CharacterHealth.ApplyAffliction(client.Character.AnimController.GetLimb(LimbType.Torso), spiderteleportPrefab.Instantiate(1))
    end)

    Hook.Add("mementostorage", function(effect, deltaTime, item, targets, worldPosition, element)
        -- TODO: memento conserves the condition and quality of the item. items within items are just placed in the central container. cache items at start of round so on roundend it goes back to what you had.
        local caster = item.ParentInventory.Owner
        
        memories[caster.Name] = nil

        local finalstring = ''

        for item in item.OwnInventory.GetAllItems(false) do
            local stored = item.Prefab.Identifier
            print(stored)

            finalstring = finalstring .. tostring(stored) .. ","
        end

        local f = assert(io.open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', "rb"))
        local content = f:read("*all")
        f:close()

        finalstring = content .. tostring(Util.FindClientCharacter(caster).SteamID) .. ':' .. finalstring .. '\n'

        File.Write('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\MEMENTO.txt', finalstring)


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

    Hook.Add("hook_learnscroll", function(effect, deltaTime, item, targets, worldPosition, element)
        local student = item.ParentInventory.Owner
        
        local learntspell = element.GetAttributeString("custom", "default value")
        if learntspell ~= "Cantrips1" then
            student.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_" .. learntspell, true, 1, true)
        else
            student.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Clavis", true, 1, true)
            student.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Flammula", true, 1, true)
            student.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_Penicillus", true, 1, true)
            student.Info.ChangeSavedStatValue(StatTypes.None, 1, "spell_" .. learntspell, true, 1, true)
        end
        student.CharacterHealth.ApplyAffliction(student.AnimController.GetLimb(LimbType.Torso), learntsomethingPrefab.Instantiate(1))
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

    Hook.Add("roundEnd", "reset stuff", function ()
        roundhasstarted = false
        for _, characters in pairs(Character.CharacterList) do
            if characters.Info.GetSavedStatValue(StatTypes.None, "dominus_tempocost") > 0 then
                characters.Info.ResetSavedStatValue("dominus_tempocost")
            end
        end
    end)

    Hook.Add("roundStart", "start stuff", function ()
        roundhasstarted = true
    end)

end