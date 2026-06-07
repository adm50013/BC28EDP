table 33066116 "Building Master"

{
    LookupPageId = "Building Master List";
    DrillDownPageId = "Building Master List";
    fields
    {
        field(1; "Building Code"; Code[20]) { }
        field(2; "Building Name"; Text[100]) { }
        // field(3; "Campus Code"; Code[10])
        // {
        //     TableRelation = "Campus Setup"."Campus Code";
        // }
    }

    keys
    {
        key(PK; "Building Code")
        {
            Clustered = true;
        }
    }
}