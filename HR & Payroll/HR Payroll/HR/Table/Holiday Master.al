table 33066360 "Holiday Master"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Description"; Text[100]) { }

        field(3; "From Date"; Date) { }
        field(4; "To Date"; Date) { }

        field(5; "Type"; Enum "Holiday Type") { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}