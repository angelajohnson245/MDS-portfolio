```mermaid
erDiagram
    STUDENT {
        string Email PK
        string Name
        string Major
        string Level
    }

    PROFESSOR {
        string Email PK
        string Name
        string Office
        string Rank
        float Salary
    }

    DEPARTMENT {
        string DeptID PK
        string Name
        string Office_Location
    }

    COURSE {
        string CourseNumber PK
        string SectionNumber PK
        string Semester PK
        string Title
        int Units
    }

    ENROLLMENT {
        string Email PK, FK
        string CourseNumber PK, FK
        string SectionNumber PK, FK
        string Semester PK, FK
        string Grade
    }

    TA_ASSIGNMENT {
        string CourseNumber PK, FK
        string SectionNumber PK, FK
        string Semester PK, FK
        string TA_Email PK, FK
    }

    DEPARTMENT ||--o{ PROFESSOR : employs
    DEPARTMENT ||--o{ COURSE : offers
    PROFESSOR ||--o{ COURSE : teaches
    STUDENT }o--o{ COURSE : enrolls_in
    STUDENT ||--o{ ENROLLMENT : enrollment
    COURSE ||--o{ ENROLLMENT : enrollment
    STUDENT ||--o{ TA_ASSIGNMENT : is_TA
    COURSE ||--|| TA_ASSIGNMENT : has_TA
```
