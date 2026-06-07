table 33066126 "Space Type Master"
{
    Caption = 'Space Type Master';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Description"; Text[100]) { }

        field(3; "Prefix"; Code[10]) { }
        field(4; "Is Room"; Boolean) { }
        field(5; "Is Lab"; Boolean) { }
        field(6; "Is Open Area"; Boolean) { }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }
}