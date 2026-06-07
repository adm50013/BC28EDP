table 33066112 "Asset Cue"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Primary Key"; Integer) { }
        field(2; "Total Assets"; Integer) { }
        field(3; "Assigned Assets"; Integer) { }
        field(4; "Deployed Assets"; Integer) { }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}