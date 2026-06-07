table 33066364 "Weekly Off Applicability"
{
    fields
    {
        field(1; "Weekly Off Code"; Code[20])
        {
            TableRelation = "Weekly Off";
        }

        field(2; "Applies To"; Enum "Applies To Type") { }

        field(3; "Reference Code"; Code[20])
        {
            //     TableRelation =
            // if ("Applies To" = const(HRGroup)) "HR Group"
            //     else if ("Applies To" = const(Employee)) Employee
            //     else if ("Applies To" = const(Department)) Employee."Global Dimension 1 Code";
            TableRelation =
            if ("Applies To" = const(HRGroup)) "HR Group".Code
            else if ("Applies To" = const(Employee)) Employee."No."
            else if ("Applies To" = const(Department)) "Dimension Value".Code
                where("Dimension Code" = const('DEPARTMENT'));

        }
    }

    keys
    {
        key(PK; "Weekly Off Code", "Applies To", "Reference Code")
        {
            Clustered = true;
        }
    }
}