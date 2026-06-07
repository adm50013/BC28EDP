table 33066394 "Payroll Variable Entry Line"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Code"; Code[20])
        {

        }
        field(2; "Line No"; Integer)
        {
            Editable = false;
        }
        field(3; "Componant Code"; Code[20])
        {
            Editable = false;
        }
        field(4; "Employee No."; Code[20])
        {
            TableRelation = Employee."No.";
        }
        field(6; "Name"; Text[150])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name" where("No." = field("Employee No.")));
        }
        field(7; Amount; Decimal)
        {

        }
        field(10; "HR Group"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."HR Group Code" where("No." = field("Employee No.")));
        }


    }

    keys
    {
        key(Key1; Code, "Componant Code", "Line No")
        {
            Clustered = true;
        }
        key(key2; Code, "Employee No.", "Componant Code")
        {
            Unique = true;
        }
    }



    var
        myInt: Integer;

    trigger OnInsert()
    var
        VariableLine: Record "Payroll Variable Entry Line";
    begin
        VariableLine.SetRange(Code, Code);
        VariableLine.SetRange("Componant Code", "Componant Code");
        if VariableLine.FindLast() then
            "Line No" := VariableLine."Line No" + 10000
        else
            "Line No" := 10000;

        // if "Line No" = 0 then begin
        //     VariableLine.SetRange(Code, Code);

        //     if VariableLine.FindLast() then
        //         "Line No" := VariableLine."Line No" + 10000
        //     else
        //         "Line No" := 10000;
        // end;
    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}