table 33066372 "Salary Structure Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Structure Code"; Code[20])
        {
            TableRelation = "Salary Structure Header".Code;

            Editable = false;
        }

        field(2; "Component Code"; Code[20])
        {
            TableRelation = "Salary Component".Code where("Statutory Type" = filter(None | TDS));

        }

        field(3; "Calculation Type"; Option)
        {
            OptionMembers = Fixed,Percentage;
            CalcFormula = Lookup("Salary Component"."Calculation Type" WHERE(Code = FIELD("Component Code")));
            FieldClass = FlowField;
        }
        field(11; Type; Option)
        {

            OptionMembers = Earning,Deduction;
            CalcFormula = Lookup("Salary Component".Type WHERE(Code = FIELD("Component Code")));
            FieldClass = FlowField;
        }

        field(4; Value; Decimal)
        {
            CalcFormula = Lookup("Salary Component"."Default Value" WHERE(Code = FIELD("Component Code")));
            FieldClass = FlowField;
            Editable = false;
        }
        field(10; "Component Name"; Text[50])
        {
            CalcFormula = Lookup("Salary Component".Description WHERE(Code = FIELD("Component Code")));
            FieldClass = FlowField;
        }

    }

    keys
    {
        key(PK; "Structure Code", "Component Code") { Clustered = true; }
    }
}