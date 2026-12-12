USE [master]
GO
CREATE DATABASE [CricketManagementSystem]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'CricketManagementSystem', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\CricketManagementSystem.mdf' , SIZE = 8192KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'CricketManagementSystem_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\CricketManagementSystem_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [CricketManagementSystem] SET COMPATIBILITY_LEVEL = 170
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [CricketManagementSystem].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [CricketManagementSystem] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ARITHABORT OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET AUTO_CLOSE ON 
GO
ALTER DATABASE [CricketManagementSystem] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [CricketManagementSystem] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [CricketManagementSystem] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET  ENABLE_BROKER 
GO
ALTER DATABASE [CricketManagementSystem] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [CricketManagementSystem] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET RECOVERY SIMPLE 
GO
ALTER DATABASE [CricketManagementSystem] SET  MULTI_USER 
GO
ALTER DATABASE [CricketManagementSystem] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [CricketManagementSystem] SET DB_CHAINING OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [CricketManagementSystem] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [CricketManagementSystem] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [CricketManagementSystem] SET OPTIMIZED_LOCKING = OFF 
GO
ALTER DATABASE [CricketManagementSystem] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
ALTER DATABASE [CricketManagementSystem] SET QUERY_STORE = ON
GO
ALTER DATABASE [CricketManagementSystem] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [CricketManagementSystem]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetMatchWinners] ()
RETURNS @Winners TABLE
(
    match_id INT,
    winning_team VARCHAR(100),
    winning_runs INT
)
AS
BEGIN
    INSERT INTO @Winners (match_id, winning_team, winning_runs)
    SELECT s.match_id, t.name, s.runs
    FROM Scorecard s
    JOIN Team t ON s.team_id = t.team_id
    WHERE s.result = 'Won';

    RETURN;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetPlayerAge] (@dob DATE)
RETURNS INT
AS
BEGIN
    DECLARE @age INT;
    SET @age = DATEDIFF(YEAR, @dob, GETDATE())
        - CASE
            WHEN (MONTH(@dob) > MONTH(GETDATE()))
              OR (MONTH(@dob) = MONTH(GETDATE()) AND DAY(@dob) > DAY(GETDATE()))
            THEN 1 ELSE 0
          END;
    RETURN @age;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetPlayerFullInfo] (@player_id INT)
RETURNS VARCHAR(250)
AS
BEGIN
    DECLARE @info VARCHAR(250);

    SELECT @info = name + ' (' + nationality + ') - ' + role
    FROM Player
    WHERE player_id = @player_id;

    IF @info IS NULL
        SET @info = 'Player not found';

    RETURN @info;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetPlayerPerformanceSummary] (@player_id INT)
RETURNS @Performance TABLE
(
    match_id INT,
    runs INT,
    wickets INT,
    performance_rating VARCHAR(20)
)
AS
BEGIN
    INSERT INTO @Performance (match_id, runs, wickets, performance_rating)
    SELECT
        match_id,
        runs,
        wickets,
        CASE
            WHEN runs >= 100 THEN 'Good'
            WHEN runs BETWEEN 50 AND 99 THEN 'Average'
            ELSE 'Poor'
        END
    FROM Match_Players
    WHERE player_id = @player_id;

    RETURN;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetPlayerTotalRuns] (@player_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @total INT;
    SELECT @total = SUM(runs) FROM Match_Players WHERE player_id = @player_id;
    RETURN ISNULL(@total, 0);
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetStadiumSizeCategory] (@capacity INT)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @category VARCHAR(20);

    IF @capacity < 20000
        SET @category = 'Small';
    ELSE IF @capacity BETWEEN 20000 AND 50000
        SET @category = 'Medium';
    ELSE
        SET @category = 'Large';

    RETURN @category;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetTeamPlayerCount] (@team_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @cnt INT;
    SELECT @cnt = COUNT(*) FROM Player WHERE team_id = @team_id;
    RETURN ISNULL(@cnt, 0);
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetTeamSummary] (@team_id INT)
RETURNS @Summary TABLE
(
    team_name VARCHAR(100),
    country VARCHAR(50),
    coach_name VARCHAR(100),
    total_players INT
)
AS
BEGIN
    DECLARE @team_name VARCHAR(100), @country VARCHAR(50), @coach_name VARCHAR(100), @player_count INT;

    SELECT @team_name = t.name, @country = t.country, @coach_name = c.name
    FROM Team t
    JOIN Coach c ON t.coach_id = c.coach_id
    WHERE t.team_id = @team_id;

    SELECT @player_count = COUNT(*) FROM Player WHERE team_id = @team_id;

    IF @team_name IS NOT NULL
    BEGIN
        INSERT INTO @Summary (team_name, country, coach_name, total_players)
        VALUES (@team_name, @country, @coach_name, ISNULL(@player_count, 0));
    END

    RETURN;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Player](
	[player_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[dob] [date] NULL,
	[nationality] [varchar](50) NULL,
	[role] [varchar](30) NULL,
	[batting_style] [varchar](30) NULL,
	[bowling_style] [varchar](30) NULL,
	[team_id] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[player_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetPlayersByTeam] (@team_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT player_id, name, role, batting_style, bowling_style
    FROM Player
    WHERE team_id = @team_id
);
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Match](
	[match_id] [int] NOT NULL,
	[tournament_id] [int] NULL,
	[stadium_id] [int] NULL,
	[match_date] [date] NULL,
	[format] [varchar](30) NULL,
	[status] [varchar](30) NULL,
PRIMARY KEY CLUSTERED 
(
	[match_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetMatchesByTournament] (@tournament_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT match_id, match_date, format, status, stadium_id
    FROM Match
    WHERE tournament_id = @tournament_id
);
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Match_Players](
	[match_id] [int] NOT NULL,
	[player_id] [int] NOT NULL,
	[team_id] [int] NULL,
	[runs] [int] NULL,
	[wickets] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[match_id] ASC,
	[player_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Arid0223_CricketManagementSystem_fn_GetTopScorers] (@min_runs INT)
RETURNS TABLE
AS
RETURN
(
    SELECT mp.match_id, p.name AS player_name, mp.runs, mp.wickets
    FROM Match_Players mp
    JOIN Player p ON mp.player_id = p.player_id
    WHERE mp.runs >= @min_runs
);
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Coach](
	[coach_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[nationality] [varchar](50) NULL,
	[dob] [date] NULL,
	[experience] [int] NULL,
	[details] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[coach_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Match_Umpires](
	[match_id] [int] NOT NULL,
	[umpire_id] [int] NOT NULL,
	[umpire_role] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[match_id] ASC,
	[umpire_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Scorecard](
	[scorecard_id] [int] NOT NULL,
	[match_id] [int] NULL,
	[team_id] [int] NULL,
	[runs] [int] NULL,
	[wickets] [int] NULL,
	[overs] [decimal](5, 2) NULL,
	[result] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[scorecard_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Stadium](
	[stadium_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[location] [varchar](150) NULL,
	[capacity] [int] NULL,
	[country] [varchar](50) NULL,
PRIMARY KEY CLUSTERED 
(
	[stadium_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Team](
	[team_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[country] [varchar](50) NULL,
	[coach_id] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[team_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tournament](
	[tournament_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[description] [varchar](255) NULL,
	[start_date] [date] NULL,
	[end_date] [date] NULL,
PRIMARY KEY CLUSTERED 
(
	[tournament_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Umpire](
	[umpire_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[nationality] [varchar](50) NULL,
	[experience] [int] NULL,
	[level] [varchar](30) NULL,
PRIMARY KEY CLUSTERED 
(
	[umpire_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[user_id] [int] NOT NULL,
	[name] [varchar](100) NULL,
	[email] [varchar](100) NULL,
	[role] [varchar](30) NULL,
PRIMARY KEY CLUSTERED 
(
	[user_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Match]  WITH CHECK ADD FOREIGN KEY([stadium_id])
REFERENCES [dbo].[Stadium] ([stadium_id])
GO
ALTER TABLE [dbo].[Match]  WITH CHECK ADD FOREIGN KEY([tournament_id])
REFERENCES [dbo].[Tournament] ([tournament_id])
GO
ALTER TABLE [dbo].[Match_Players]  WITH CHECK ADD FOREIGN KEY([match_id])
REFERENCES [dbo].[Match] ([match_id])
GO
ALTER TABLE [dbo].[Match_Players]  WITH CHECK ADD FOREIGN KEY([player_id])
REFERENCES [dbo].[Player] ([player_id])
GO
ALTER TABLE [dbo].[Match_Players]  WITH CHECK ADD FOREIGN KEY([team_id])
REFERENCES [dbo].[Team] ([team_id])
GO
ALTER TABLE [dbo].[Match_Umpires]  WITH CHECK ADD FOREIGN KEY([match_id])
REFERENCES [dbo].[Match] ([match_id])
GO
ALTER TABLE [dbo].[Match_Umpires]  WITH CHECK ADD FOREIGN KEY([umpire_id])
REFERENCES [dbo].[Umpire] ([umpire_id])
GO
ALTER TABLE [dbo].[Player]  WITH CHECK ADD FOREIGN KEY([team_id])
REFERENCES [dbo].[Team] ([team_id])
GO
ALTER TABLE [dbo].[Scorecard]  WITH CHECK ADD FOREIGN KEY([match_id])
REFERENCES [dbo].[Match] ([match_id])
GO
ALTER TABLE [dbo].[Scorecard]  WITH CHECK ADD FOREIGN KEY([team_id])
REFERENCES [dbo].[Team] ([team_id])
GO
ALTER TABLE [dbo].[Team]  WITH CHECK ADD FOREIGN KEY([coach_id])
REFERENCES [dbo].[Coach] ([coach_id])
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_AddMatch]
    @match_id INT,
    @tournament_id INT,
    @stadium_id INT,
    @match_date DATE,
    @format VARCHAR(30),
    @status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Match WHERE match_id = @match_id)
    BEGIN
        PRINT 'Error: Match ID already exists.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Tournament WHERE tournament_id = @tournament_id)
    BEGIN
        PRINT 'Error: Tournament ID does not exist.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Stadium WHERE stadium_id = @stadium_id)
    BEGIN
        PRINT 'Error: Stadium ID does not exist.';
        RETURN;
    END

    INSERT INTO Match (match_id, tournament_id, stadium_id, match_date, format, status)
    VALUES (@match_id, @tournament_id, @stadium_id, @match_date, @format, @status);

    PRINT 'Match scheduled successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_AddPlayer]
    @player_id INT,
    @name VARCHAR(100),
    @dob DATE,
    @nationality VARCHAR(50),
    @role VARCHAR(30),
    @batting_style VARCHAR(30),
    @bowling_style VARCHAR(30),
    @team_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Player WHERE player_id = @player_id)
    BEGIN
        PRINT 'Error: A player with this Player ID already exists.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Team WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Team ID does not exist. Cannot add player.';
        RETURN;
    END

    INSERT INTO Player (player_id, name, dob, nationality, role, batting_style, bowling_style, team_id)
    VALUES (@player_id, @name, @dob, @nationality, @role, @batting_style, @bowling_style, @team_id);

    PRINT 'Player added successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_AddScorecard]
    @scorecard_id INT,
    @match_id INT,
    @team_id INT,
    @runs INT,
    @wickets INT,
    @overs DECIMAL(5,2),
    @result VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Match WHERE match_id = @match_id)
    BEGIN
        PRINT 'Error: Match ID does not exist.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Team WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Team ID does not exist.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Scorecard WHERE match_id = @match_id AND team_id = @team_id)
    BEGIN
        PRINT 'Error: A scorecard for this team in this match already exists.';
        RETURN;
    END

    IF @wickets > 10
    BEGIN
        PRINT 'Error: Wickets cannot exceed 10.';
        RETURN;
    END

    INSERT INTO Scorecard (scorecard_id, match_id, team_id, runs, wickets, overs, result)
    VALUES (@scorecard_id, @match_id, @team_id, @runs, @wickets, @overs, @result);

    PRINT 'Scorecard added successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_AddTeam]
    @team_id INT,
    @name VARCHAR(100),
    @country VARCHAR(50),
    @coach_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Team WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Team ID already exists.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Coach WHERE coach_id = @coach_id)
    BEGIN
        PRINT 'Error: Coach ID does not exist.';
        RETURN;
    END

    INSERT INTO Team (team_id, name, country, coach_id)
    VALUES (@team_id, @name, @country, @coach_id);

    PRINT 'Team added successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_AssignUmpireToMatch]
    @match_id INT,
    @umpire_id INT,
    @umpire_role VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Match WHERE match_id = @match_id)
    BEGIN
        PRINT 'Error: Match ID does not exist.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Umpire WHERE umpire_id = @umpire_id)
    BEGIN
        PRINT 'Error: Umpire ID does not exist.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Match_Umpires WHERE match_id = @match_id AND umpire_id = @umpire_id)
    BEGIN
        PRINT 'Error: This umpire is already assigned to this match.';
        RETURN;
    END

    INSERT INTO Match_Umpires (match_id, umpire_id, umpire_role)
    VALUES (@match_id, @umpire_id, @umpire_role);

    PRINT 'Umpire assigned to match successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_DeletePlayer]
    @player_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Player WHERE player_id = @player_id)
    BEGIN
        PRINT 'Error: Player not found.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Match_Players WHERE player_id = @player_id)
    BEGIN
        PRINT 'Error: Cannot delete player. Match records exist for this player.';
        RETURN;
    END

    DELETE FROM Player WHERE player_id = @player_id;

    PRINT 'Player deleted successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_DeleteTeam]
    @team_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Team WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Team not found.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Player WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Cannot delete team. Players are still assigned to this team.';
        RETURN;
    END

    DELETE FROM Team WHERE team_id = @team_id;

    PRINT 'Team deleted successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_GetPlayerDetails]
    @player_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Player WHERE player_id = @player_id)
    BEGIN
        PRINT 'Error: Player not found.';
        RETURN;
    END

    SELECT p.player_id, p.name, p.dob, p.nationality, p.role,
           p.batting_style, p.bowling_style, t.name AS team_name
    FROM Player p
    JOIN Team t ON p.team_id = t.team_id
    WHERE p.player_id = @player_id;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_GetTeamPlayers]
    @team_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Team WHERE team_id = @team_id)
    BEGIN
        PRINT 'Error: Team not found.';
        RETURN;
    END

    SELECT player_id, name, role, batting_style, bowling_style
    FROM Player
    WHERE team_id = @team_id;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_GetTournamentMatches]
    @tournament_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Tournament WHERE tournament_id = @tournament_id)
    BEGIN
        PRINT 'Error: Tournament not found.';
        RETURN;
    END

    SELECT m.match_id, m.match_date, m.format, m.status, s.name AS stadium_name
    FROM Match m
    JOIN Stadium s ON m.stadium_id = s.stadium_id
    WHERE m.tournament_id = @tournament_id;
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_UpdateMatchStatus]
    @match_id INT,
    @new_status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Match WHERE match_id = @match_id)
    BEGIN
        PRINT 'Error: Match not found.';
        RETURN;
    END

    IF @new_status NOT IN ('Scheduled', 'Completed', 'Cancelled')
    BEGIN
        PRINT 'Error: Invalid status. Allowed values: Scheduled, Completed, Cancelled.';
        RETURN;
    END

    UPDATE Match
    SET status = @new_status
    WHERE match_id = @match_id;

    PRINT 'Match status updated successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Arid0223_CricketManagementSystem_sp_UpdatePlayerTeam]
    @player_id INT,
    @new_team_id INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Player WHERE player_id = @player_id)
    BEGIN
        PRINT 'Error: Player not found.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Team WHERE team_id = @new_team_id)
    BEGIN
        PRINT 'Error: Target Team ID does not exist.';
        RETURN;
    END

    UPDATE Player
    SET team_id = @new_team_id
    WHERE player_id = @player_id;

    PRINT 'Player team updated successfully.';
END
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Coach_Insert]
ON [dbo].[Coach]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya coach successfully add ho gaya hai.';
END
GO
ALTER TABLE [dbo].[Coach] ENABLE TRIGGER [trg_Coach_Insert]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Match_Insert]
ON [dbo].[Match]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya match schedule ho gaya hai.';
END
GO
ALTER TABLE [dbo].[Match] ENABLE TRIGGER [trg_Match_Insert]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Match_Update]
ON [dbo].[Match]
AFTER UPDATE
AS
BEGIN
    PRINT 'Match ki details update ho gayi hain.';
END
GO
ALTER TABLE [dbo].[Match] ENABLE TRIGGER [trg_Match_Update]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Player_Delete]
ON [dbo].[Player]
AFTER DELETE
AS
BEGIN
    PRINT 'Ek player delete kar diya gaya hai.';
END
GO
ALTER TABLE [dbo].[Player] ENABLE TRIGGER [trg_Player_Delete]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Player_Insert]
ON [dbo].[Player]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya player successfully add ho gaya hai.';
END
GO
ALTER TABLE [dbo].[Player] ENABLE TRIGGER [trg_Player_Insert]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Player_Update]
ON [dbo].[Player]
AFTER UPDATE
AS
BEGIN
    PRINT 'Player ki information update ho gayi hai.';
END
GO
ALTER TABLE [dbo].[Player] ENABLE TRIGGER [trg_Player_Update]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Scorecard_Insert]
ON [dbo].[Scorecard]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya scorecard record add ho gaya hai.';
END
GO
ALTER TABLE [dbo].[Scorecard] ENABLE TRIGGER [trg_Scorecard_Insert]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Team_Delete]
ON [dbo].[Team]
AFTER DELETE
AS
BEGIN
    PRINT 'Ek team delete kar di gayi hai.';
END
GO
ALTER TABLE [dbo].[Team] ENABLE TRIGGER [trg_Team_Delete]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Team_Insert]
ON [dbo].[Team]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya team successfully register ho gayi hai.';
END
GO
ALTER TABLE [dbo].[Team] ENABLE TRIGGER [trg_Team_Insert]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TRIGGER [dbo].[trg_Tournament_Insert]
ON [dbo].[Tournament]
AFTER INSERT
AS
BEGIN
    PRINT 'Naya tournament successfully create ho gaya hai.';
END
GO
ALTER TABLE [dbo].[Tournament] ENABLE TRIGGER [trg_Tournament_Insert]
GO
USE [master]
GO
ALTER DATABASE [CricketManagementSystem] SET  READ_WRITE 
GO
