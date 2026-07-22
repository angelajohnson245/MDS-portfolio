```mermaid
classDiagram
    class Student {
        +String email
        +String name
        +String major
        +String level
    }

    class Professor {
        +String email
        +String name
        +String office
        +String rank
        +float salary
    }

    class Department {
        +String deptID
        +String name
        +String officeLocation
    }

    class Course {
        +String courseNumber
        +String sectionNumber
        +String semester
        +String title
        +int units
    }

    class Enrollment {
        +String grade
    }

    class TA_Assignment {
    }

    Department "1" --> "0..*" Professor : employs
    Department "1" --> "1..*" Course : offers
    Professor "1" --> "0..*" Course : teaches
    Student "0..*" --> "0..*" Course : enrolls_in
    Student "0..*" --> "0..*" Enrollment
    Course "0..*" --> "0..*" Enrollment
    Course "0..1" --> "0..*" TA_Assignment : TA
    Student "0..*" --> "0..*" TA_Assignment : is_TA
```
