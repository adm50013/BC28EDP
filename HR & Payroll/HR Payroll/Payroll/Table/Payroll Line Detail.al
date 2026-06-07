table 33066367 "Payroll Line Detail"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Payroll No."; Code[20])
        {
            trigger OnValidate()
            var
                PayrollHeader: Record "Payroll Header";
            begin
                if PayrollHeader.Get("Payroll No.") then
                    "Salary Cycle Code" := PayrollHeader."Salary Cycle Code";
            end;
        }
        field(2; "Employee No."; Code[20]) { }

        field(3; "Component Code"; Code[20])
        {
            TableRelation = "Salary Component".Code;
            trigger OnValidate()
            var
                SalaryComponant: Record "Salary Component";
            begin
                if SalaryComponant.Get("Component Code") then
                    "Statutory Type" := SalaryComponant."Statutory Type";
            end;
        }

        field(4; Amount; Decimal) { }

        field(5; Type; Option)
        {
            OptionMembers = Earning,Deduction,EmployerContribution;
        }
        field(6; "Statutory Type"; Enum "Statutory Type") { }
        field(15; "Salary Cycle Code"; Code[20]) { }

        field(20; "Percentage"; Decimal)
        {
            Caption = 'Percentage';
        }
    }

    keys
    {
        key(PK; "Payroll No.", "Employee No.", "Component Code") { Clustered = true; }
    }
}