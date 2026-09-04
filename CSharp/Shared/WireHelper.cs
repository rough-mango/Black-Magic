using System;
using System.Reflection;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Items.Components;

namespace BlackMagicMod
{
    class WirePanelHelperPlugin : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.WirePanelHelper";
        private readonly Harmony harmony;
        private static bool hasRegisteredLuaGlobal;

        public WirePanelHelperPlugin()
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

        private static void AddDisconnectedWire(ConnectionPanel panel, Wire wire)
        {
            if (panel == null || wire == null) { return; }
            panel.DisconnectedWires.Add(wire);
        }

        [HarmonyPatch(typeof(Character), nameof(Character.Update))]
        public static class Patch_RegisterLuaGlobal
        {
            static void Postfix()
            {
                if (hasRegisteredLuaGlobal) { return; }
                if (LuaCsSetup.Instance?.Lua == null) { return; }

                hasRegisteredLuaGlobal = true;
                Action<ConnectionPanel, Wire> del = AddDisconnectedWire;
                LuaCsSetup.Instance.Lua.Globals["AddDisconnectedWire"] = del;
            }
        }
    }
}