using System.Collections.Generic;

namespace TechnoTown.Missions
{
    public class MissionDef
    {
        public string id;
        public string title;
        public string objective; // single clear learning objective
        public string npcIntroDialogueId;
        public string npcDoneDialogueId;
        public string npcName;
        public string hint1;
        public string hint2;
        public string hint3;
        public string debrief;
        public string rewardFlag;
    }

    public static class MissionDatabase
    {
        public static readonly Dictionary<string, MissionDef> All = new Dictionary<string, MissionDef>();

        static MissionDatabase()
        {
            Register(new MissionDef
            {
                id = "m1_lampadaire",
                title = "Le lampadaire en panne",
                objective = "Comprendre la fonction d'usage d'un objet technique et identifier sa chaîne d'énergie (alimenter, distribuer, convertir, transmettre).",
                npcIntroDialogueId = "npc_lea_intro",
                npcDoneDialogueId = "npc_lea_done",
                npcName = "Léa",
                hint1 = "Fonction d'usage du lampadaire : éclairer la rue. Cherche d'où vient l'énergie.",
                hint2 = "La chaîne d'énergie suit 4 blocs : ALIMENTER -> DISTRIBUER -> CONVERTIR -> TRANSMETTRE.",
                hint3 = "Ordre attendu : Réseau électrique (alimenter) -> Interrupteur/câble (distribuer) -> Ampoule LED (convertir) -> Luminaire (transmettre la lumière).",
                debrief = "Tu as relié un besoin (éclairer) à une solution technique et identifié sa chaîne d'énergie. C'est une base pour analyser n'importe quel objet technique.",
                rewardFlag = "lampadaire_fixed"
            });

            Register(new MissionDef
            {
                id = "m2_collecte",
                title = "Le point de collecte déborde",
                objective = "Choisir une solution technique adaptée à un besoin en tenant compte des contraintes et des propriétés des matériaux.",
                npcIntroDialogueId = "npc_malik_intro",
                npcDoneDialogueId = "npc_malik_done",
                npcName = "Malik",
                hint1 = "Relis le besoin : permettre aux habitants de trier facilement, dehors, sans que ça casse.",
                hint2 = "Compare les contraintes : résistance à la pluie, coût, lisibilité (couleurs), encombrement.",
                hint3 = "La meilleure option combine : bacs en plastique recyclé (résistant/pluie, léger), 3 compartiments colorés (tri facile), taille adaptée à la place.",
                debrief = "Tu as justifié un choix technique à partir d'un besoin et de contraintes (usage, matériaux, coût). C'est la démarche de conception.",
                rewardFlag = "collecte_fixed"
            });

            Register(new MissionDef
            {
                id = "m3_carrefour",
                title = "Carrefour sécurisé",
                objective = "Identifier une chaîne d'information simple (acquérir, traiter, communiquer) pour répondre à un besoin de sécurité.",
                npcIntroDialogueId = "npc_nora_intro",
                npcDoneDialogueId = "npc_nora_done",
                npcName = "Nora",
                hint1 = "Le besoin : sécuriser la traversée des piétons. Quel signal peut prévenir les voitures ?",
                hint2 = "Chaîne d'information : ACQUÉRIR (un bouton/capteur détecte le piéton) -> TRAITER (un automate décide) -> COMMUNIQUER (le feu change).",
                hint3 = "Solution adaptée : bouton piéton (acquérir) + programmateur (traiter) + feu piéton/voiture (communiquer). Le panneau seul ne détecte pas la demande.",
                debrief = "Tu as configuré une chaîne d'information pour automatiser une réponse à un besoin. Acquérir/Traiter/Communiquer se retrouve dans de nombreux systèmes du quotidien.",
                rewardFlag = "carrefour_fixed"
            });
        }

        private static void Register(MissionDef def) { All[def.id] = def; }
        public static MissionDef Get(string id) => All.TryGetValue(id, out var d) ? d : null;
    }
}

