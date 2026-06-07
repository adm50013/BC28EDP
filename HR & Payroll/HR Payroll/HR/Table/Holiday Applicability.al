table 33066362 "Holiday Applicability"
{
    fields
    {
        field(1; "Holiday Code"; Code[20])
        {
            TableRelation = "Holiday Master";
        }

        field(2; "Applies To"; Enum "Holiday Applies To") { }

        field(3; "Reference Code"; Code[20])
        {
            Caption = 'Reference Code';
            TableRelation =
            if ("Applies To" = const(HRGroup)) "HR Group".Code
            else if ("Applies To" = const(Employee)) Employee."No."
            else if ("Applies To" = const(Department)) "Dimension Value".Code
                where("Dimension Code" = const('DEPARTMENT'));
        }
    }

    keys
    {
        key(PK; "Holiday Code", "Applies To", "Reference Code")
        {
            Clustered = true;
        }
    }
}