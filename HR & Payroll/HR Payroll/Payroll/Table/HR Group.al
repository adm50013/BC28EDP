table 33066365 "HR Group"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Description"; Text[100]) { }

        field(10; "Shift Code"; Code[20])
        {
            TableRelation = "Shift Master".Code;
        }
        field(4; "Shift Description"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Shift Master".Description where(Code = field("Shift Code")));

        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }
}