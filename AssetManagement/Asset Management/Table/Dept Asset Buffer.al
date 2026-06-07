table 33066118 "Dept Asset Buffer"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; Department; Code[20]) { }
        field(2; "Item No."; Code[20]) { }
        field(3; Description; Text[100]) { }
        field(4; "Total Qty"; Integer) { }
    }

    keys
    {
        key(PK; Department, "Item No.") { Clustered = true; }
    }
}