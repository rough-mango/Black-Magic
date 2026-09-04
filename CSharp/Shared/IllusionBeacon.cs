using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using Microsoft.Xna.Framework;
using HarmonyLib;
using Barotrauma;
using Barotrauma.Extensions;
using Barotrauma.Items.Components;
using System.Reflection.PortableExecutable;
using System.IO;

namespace IllusionBeacon
{
    partial class IllusionBeaconPatch : IAssemblyPlugin
    {
        private const string harmony_id = "BlackMagic.IllusionBeacon";
        private readonly Harmony harmony;

        public IllusionBeaconPatch()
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

        private static List<ulong> ReadIllusionistSteamIds(string outgoingFilePath)
        {
            List<ulong> steamIds = new List<ulong>();
            if (!File.Exists(outgoingFilePath)) { return steamIds; }

            foreach (string line in File.ReadAllLines(outgoingFilePath))
            {
                if (!line.StartsWith("ILLUSIONISTS:")) { continue; }

                string remainder = line.Substring("ILLUSIONISTS:".Length);
                foreach (string entry in remainder.Split(new[] { ':', ',' }, System.StringSplitOptions.RemoveEmptyEntries))
                {
                    string trimmed = entry.Trim();
                    if (trimmed.Length == 0) { continue; }
                    if (ulong.TryParse(trimmed, out ulong steamId))
                    {
                        steamIds.Add(steamId);
                    }
                }
            }

            return steamIds;
        }

        [HarmonyPatch(typeof(Level), nameof(Level.CreateBeaconStation))]
        public static class Patch_CreateBeaconStation
        {
            private const string BeaconSubPath = "LocalMods/BlackMagic/headspace.sub";
            private const string OutgoingFilePath = "LocalMods/BlackMagic/CSHARP_OUTGOING.txt";
            private const string IncomingFilePath = "LocalMods/BlackMagic/CSHARP_INCOMING_DOMINUS.txt";
            private const float LeftMargin = -10000f;
            private const float SpacingPerSub = 5000f;

            static void Postfix(Level __instance)
            {
                if (__instance == null) { return; }

                List<ulong> illusionistSteamIds = ReadIllusionistSteamIds(OutgoingFilePath);
                if (illusionistSteamIds.Count == 0) { return; }

                List<Submarine> existingBeacons = Submarine.Loaded
                    .Where(sub => sub?.Info?.FilePath == BeaconSubPath)
                    .ToList();

                for (int i = existingBeacons.Count; i < illusionistSteamIds.Count; i++)
                {
                    SubmarineInfo info = new SubmarineInfo(BeaconSubPath);
                    Submarine beacon = Submarine.Load(info, false, IdRemap.DiscardId);
                    if (beacon == null) { continue; }

                    float xOffset = LeftMargin - i * SpacingPerSub;
                    beacon.SetPosition(new Vector2(xOffset, __instance.StartPosition.Y));
                    existingBeacons.Add(beacon);
                }

                List<string> lines = new List<string>();
                for (int i = 0; i < existingBeacons.Count && i < illusionistSteamIds.Count; i++)
                {
                    lines.Add($"DOMINUS:{illusionistSteamIds[i]}:{existingBeacons[i].ID}");
                }
                File.WriteAllLines(IncomingFilePath, lines);
            }
        }
    }
}