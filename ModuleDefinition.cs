using System.Collections.Generic;

namespaceARID0223CricketManagementSystem
{
    public class ModuleDefinition
    {
        public string Title;
        public string Table;
        public string Procedure;
        public string[] Columns;
        public string[] Keys;

        public ModuleDefinition(string title, string table, string procedure, string[] columns, params string[] keys)
        {
            Title = title; Table = table; Procedure = procedure; Columns = columns; Keys = keys;
        }

        public static List<ModuleDefinition> All()
        {
            return new List<ModuleDefinition>
            {
                new ModuleDefinition("Players","Player","sp_Player_Insert",
                    new[]{"player_id","name","dob","nationality","role","batting_style","bowling_style","team_id"},"player_id"),
                new ModuleDefinition("Teams","Team","sp_Team_Insert",
                    new[]{"team_id","name","country","coach_id"},"team_id"),
                new ModuleDefinition("Coaches","Coach","sp_Coach_Insert",
                    new[]{"coach_id","name","nationality","dob","experience","details"},"coach_id"),
                new ModuleDefinition("Users","Users","sp_Users_Insert",
                    new[]{"user_id","name","email","role"},"user_id"),
                new ModuleDefinition("Tournaments","Tournament","sp_Tournament_Insert",
                    new[]{"tournament_id","name","description","start_date","end_date"},"tournament_id"),
                new ModuleDefinition("Stadiums","Stadium","sp_Stadium_Insert",
                    new[]{"stadium_id","name","location","capacity","country"},"stadium_id"),
                new ModuleDefinition("Matches","[Match]","sp_Match_Insert",
                    new[]{"match_id","tournament_id","stadium_id","match_date","format","status"},"match_id"),
                new ModuleDefinition("Match Players","Match_Players","sp_MatchPlayers_Insert",
                    new[]{"match_id","player_id","team_id","runs","wickets"},"match_id","player_id"),
                new ModuleDefinition("Umpires","Umpire","sp_Umpire_Insert",
                    new[]{"umpire_id","name","nationality","experience","level"},"umpire_id"),
                new ModuleDefinition("Match Umpires","Match_Umpires","sp_MatchUmpires_Insert",
                    new[]{"match_id","umpire_id","umpire_role"},"match_id","umpire_id"),
                new ModuleDefinition("Scorecards","Scorecard","sp_Scorecard_Insert",
                    new[]{"scorecard_id","match_id","team_id","runs","wickets","overs","result"},"scorecard_id")
            };
        }
    }
}
