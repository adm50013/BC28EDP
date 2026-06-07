
table 33066401 "Statutory Payment Line"
{

    fields
    {
        field(1; "Payment No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Employee No."; Code[20]) { }
        field(4; "Payroll No."; Code[20]) { }

        field(5; "Component Code"; Code[20])
        {
            TableRelation = "Salary Component";
        }

        field(6; "Statutory Type"; Enum "Statutory Type") { }

        field(7; Type; Option)
        {
            OptionMembers = Earning,Deduction,EmployerContribution;
        }

        field(8; Amount; Decimal) { }
        field(10; Name; Text[150])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name" where("No." = field("Employee No.")));
        }
    }

    keys
    {
        key(PK; "Payment No.", "Line No.")
        {
            Clustered = true;
        }
    }
}