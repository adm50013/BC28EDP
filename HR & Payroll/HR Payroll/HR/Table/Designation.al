table 33066383 "Designation"
{
    Caption = 'Designation';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            NotBlank = true;
        }

        field(2; "Description"; Text[100]) { }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
}