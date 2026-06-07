table 33066368 "Payroll Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Payroll No."; Code[20])
        {
            TableRelation = "Payroll Header"."Payroll No.";
        }

        field(2; "Employee No."; Code[20])
        {
            TableRelation = Employee."No.";
        }
        field(6; "Name"; Text[150])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Full Name" where("No." = field("Employee No.")));
        }

        field(3; "Gross Salary"; Decimal) { }
        field(4; "Total Deduction"; Decimal) { }
        field(5; "Net Salary"; Decimal) { }
        field(50; "Total Days"; Integer) { }
        field(51; "Present Days"; Decimal) { }
        field(52; "Absent Days"; Decimal) { }
        field(53; "Leave Days"; Decimal) { }
        field(54; "Half Days"; Decimal) { }
        field(55; "Overtime Hours"; Decimal) { }
        field(56; "Late Count"; Integer) { }
        field(57; "Weekly Off"; Decimal) { }
        field(58; "Holiday"; Decimal) { }
        field(59; PaidDays; Decimal) { }
    }

    keys
    {
        key(PK; "Payroll No.", "Employee No.") { Clustered = true; }
    }
}