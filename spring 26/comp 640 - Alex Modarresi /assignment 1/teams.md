```mermaid
erDiagram
    LEAGUE {
        string LeagueName
    }

    TEAM {
        string TeamName
        string LeagueName
    }

    PLAYER {
        int PlayerNumber
        string TeamName
        string LeagueName
        string PlayerName
        string Position
    }

    %% Cardinalities
    LEAGUE ||--o{ TEAM : "1 to many"
    TEAM ||--o{ PLAYER : "1 to many"

    %% Keys (Mermaid can't parse these inside the blocks)
    %% LEAGUE.LeagueName = PK
    %% TEAM.(LeagueName, TeamName) = composite PK (TeamName is partial key)
    %% PLAYER.(LeagueName, TeamName, PlayerNumber) = composite PK (PlayerNumber is partial key)
```

```mermaid
erDiagram
    LEAGUE {
        string LeagueName
    }

    TEAM {
        string TeamName
        string LeagueName
    }

    PLAYER {
        int PlayerNumber
        string TeamName
        string LeagueName
        string PlayerName
        string Position
    }

    %% Cardinalities
    LEAGUE ||--o{ TEAM : "1 to many"
    TEAM ||--o{ PLAYER : "1 to many"

    %% Primary Keys
    %% LEAGUE: LeagueName (PK)
    %% TEAM: (LeagueName, TeamName) composite PK — TeamName is partial key
    %% PLAYER: (LeagueName, TeamName, PlayerNumber) composite PK — PlayerNumber is partial key

    %% Weak Entity Notes
    %% TEAM is weak because TeamName is only unique within a League
    %% PLAYER is weak because PlayerNumber is only unique within a Team
```
