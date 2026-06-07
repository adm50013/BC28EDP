table 33066378 "Employee Punch"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }

        field(2; "Employee No."; Code[20])
        {
            TableRelation = Employee;
        }

        field(3; "Punch DateTime"; DateTime)
        {
            trigger OnValidate()
            begin
                "Punch Date" := DT2Date("Punch DateTime");
            end;
        }
        field(4; "Punch Date"; Date)
        {
            Caption = 'Punch Date';
            Editable = false;
        }
        field(5; "Source"; Option)
        {
            OptionMembers = Biometric,Manual;
        }
        field(6; "Device SN"; Text[20]) { }
        field(10; "Processed"; Boolean) { }
        field(15; Name; Text[150])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name" where("No." = field("Employee No.")));
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(SK1; "Employee No.", "Punch DateTime") { }
    }
}