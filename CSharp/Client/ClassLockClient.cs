using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;

namespace ClassLockClient
{
    partial class ClassLockClientPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.ClassLockClient";
        private readonly Harmony harmony;

        public ClassLockClientPatch()
        {
            harmony = new Harmony(harmony_id);
        }

        public void Initialize()
        {
            harmony.PatchAll(Assembly.GetExecutingAssembly());
        }

        public void OnLoadCompleted() { }
        public void PreInitPatching() { }

        public void Dispose()
        {
            harmony.UnpatchSelf();
        }

        public static class AllegianceSides
        {
            public static string SideOf(Identifier id)
            {
                string s = id.Value;
                if (s == "allegiance_amon" || s.StartsWith("amon_")) { return "amon"; }
                if (s == "allegiance_illusionist" || s.StartsWith("illusionist_")) { return "illusionist"; }
                return null;
            }
        }

        [HarmonyPatch(typeof(TalentMenu), "UpdateTalentInfo")]
        public static class Patch_HideOtherAllegiance
        {
            static void Postfix(TalentMenu __instance)
            {
                var buttons = AccessTools.Field(typeof(TalentMenu), "talentButtons").GetValue(__instance) as HashSet<TalentButton>;
                var selected = AccessTools.Field(typeof(TalentMenu), "selectedTalents").GetValue(__instance) as HashSet<Identifier>;
                var character = AccessTools.Field(typeof(TalentMenu), "character").GetValue(__instance) as Character;
                if (buttons == null || character == null) { return; }

                string chosen = null;
                foreach (TalentButton b in buttons)
                {
                    string side = AllegianceSides.SideOf(b.Identifier);
                    if (side == null) { continue; }
                    if (character.HasTalent(b.Identifier) || (selected != null && selected.Contains(b.Identifier)))
                    {
                        chosen = side;
                        break;
                    }
                }

                var allIcons = new HashSet<GUIComponent>(buttons.Select(b => b.IconComponent).Where(c => c != null));

                foreach (TalentButton b in buttons)
                {
                    string side = AllegianceSides.SideOf(b.Identifier);
                    if (side == null || b.IconComponent == null) { continue; }

                    bool visible = chosen == null || side == chosen;

                    GUIComponent c = b.IconComponent;
                    while (c != null)
                    {
                        c.Visible = visible;
                        GUIComponent parent = c.Parent;
                        // Stop before a parent that also holds another talent's icon.
                        if (parent == null || CountIcons(parent, allIcons) > 1) { break; }
                        c = parent;
                    }
                }
            }

            static int CountIcons(GUIComponent root, HashSet<GUIComponent> icons)
            {
                int n = icons.Contains(root) ? 1 : 0;
                foreach (GUIComponent child in root.Children) { n += CountIcons(child, icons); }
                return n;
            }
        }

    }
}
