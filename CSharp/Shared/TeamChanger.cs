using System.Reflection;
using HarmonyLib;
using Barotrauma;

namespace TeamChanger
{
    partial class TeamChangerPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.TeamChanger";
        private readonly Harmony harmony;
        private static bool registered = false;

        public TeamChangerPatch()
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

        public static void SetTeamChange(Character character, CharacterTeamType team, string identifier, bool aggressive)
        {
            if (character == null) { return; }
            var change = new ActiveTeamChange(team, ActiveTeamChange.TeamChangePriorities.Absolute, aggressive);
            character.TryAddNewTeamChange(identifier, change);
            character.UpdateTeam();
        }

        public static void RemoveTeamChange(Character character, string identifier)
        {
            if (character == null) { return; }
            character.TryRemoveTeamChange(identifier);
            character.UpdateTeam();
        }

        [HarmonyPatch(typeof(Character), nameof(Character.Update))]
        public static class Patch_RegisterGlobals
        {
            static void Postfix()
            {
                if (registered) { return; }
                registered = true;

                LuaCsSetup.Instance.Lua.Globals["SetTeamChange"] = (System.Action<Character, CharacterTeamType, string, bool>)SetTeamChange;
                LuaCsSetup.Instance.Lua.Globals["RemoveTeamChange"] = (System.Action<Character, string>)RemoveTeamChange;
            }
        }
    }
}