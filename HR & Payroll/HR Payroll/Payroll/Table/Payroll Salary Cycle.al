table 33066376 "Payroll Salary Cycle"
{
    DataClassification = CustomerContent;
    LookupPageId = "Payroll Salary Cycle";


    fields
    {
        field(1; "Cycle Code"; Code[20]) { }

        field(2; "Payroll Year Code"; Code[20])
        {
            TableRelation = "Payroll Year"."Year Code";
        }

        field(3; "Month No."; Integer) { }

        field(4; "Year"; Integer) { }

        field(5; "Start Date"; Date) { }

        field(6; "End Date"; Date) { }
    }

    keys
    {
        key(PK; "Cycle Code") { Clustered = true; }
        key(PK1; Year, "Month No.")
        {

        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; "Cycle Code", "Payroll Year Code", "Month No.")
        {

        }
    }
}