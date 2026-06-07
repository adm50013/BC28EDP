table 33066374 "Employee Pay Structure Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Employee No."; Code[20])
        {
            TableRelation = "Employee Pay Structure"."Employee No.";
        }

        field(2; "Effective Date"; Date)
        {
            TableRelation = "Employee Pay Structure"."Effective Date";
        }

        field(3; "Component Code"; Code[20])
        {
            TableRelation = "Salary Component".Code;

        }
        field(4; "Component Name"; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Salary Component".Description where(Code = field("Component Code")));
        }
        field(5; Type; Option)
        {
            OptionMembers = Earning,Deduction;
            FieldClass = FlowField;
            CalcFormula = lookup("Salary Component".Type where(Code = field("Component Code")));
        }
        field(6; "Calculation Type"; Option)
        {
            OptionMembers = Fixed,Percentage;
            FieldClass = FlowField;
            CalcFormula = lookup("Salary Component"."Calculation Type" where(Code = field("Component Code")));
        }
        field(7; "Default Value"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Salary Component"."Default Value" where(Code = field("Component Code")));
        }
        field(15; "Manual Override"; Boolean) { }

        field(8; Amount; Decimal)
        {
            trigger OnValidate()
            begin

                "Manual Override" := true;

                // if "Component Code" = 'BASIC' then begin

                //     UpdatePercentageLines();
                // end;

            end;
        }
    }

    keys
    {
        key(PK; "Employee No.", "Effective Date", "Component Code")
        {
            Clustered = true;
        }
    }
    local procedure UpdatePercentageLines()
    var
        PayLine: Record "Employee Pay Structure Line";
        BasicAmount: Decimal;
        NewAmount: Decimal;
    begin
        BasicAmount := Amount;

        PayLine.Reset();
        PayLine.SetRange("Employee No.", "Employee No.");
        PayLine.SetRange("Effective Date", "Effective Date");

        if PayLine.FindSet() then
            repeat
                PayLine.CalcFields("Calculation Type", "Default Value");

                if PayLine."Component Code" = 'BASIC' then
                    continue;

                if PayLine."Manual Override" then
                    continue;

                case PayLine."Calculation Type" of
                    PayLine."Calculation Type"::Percentage:
                        NewAmount := Round((BasicAmount * PayLine."Default Value") / 100, 0.01);

                    PayLine."Calculation Type"::Fixed:
                        NewAmount := PayLine."Default Value";
                end;

                if PayLine.Amount <> NewAmount then begin
                    PayLine.Amount := NewAmount;
                    PayLine.Modify();
                end;

            until PayLine.Next() = 0;
    end;

    local procedure CheckActive()
    var
        Header: Record "Employee Pay Structure";
    begin
        if Header.Get("Employee No.", "Effective Date") then begin
            Header.CalcFields("Active");

            if not Header."Active" then
                Error('Cannot modify. Employee is inactive or terminated.');
        end;
    end;

    trigger OnInsert()
    begin
        CheckActive();
    end;

    trigger OnModify()
    begin
        CheckActive();
    end;

    trigger OnDelete()
    begin
        CheckActive();
    end;
}