table 33066379 "Leave Type"
{
    Caption = 'Leave Type';
    DataClassification = CustomerContent;


    fields
    {
        // 🔹 Primary Key (independent)
        field(1; "Code"; Code[20])
        {
            NotBlank = true;
        }

        field(2; "Description"; Text[100]) { }

        // 🔹 Link to Component (THIS is correct)
        field(20; "Leave Component Code"; Code[20])
        {
            TableRelation = "Leave Component";
        }

        // 🔹 Rules
        // field(10; "Paid"; Boolean)
        // {
        //     Caption = 'Paid Leave';
        // }

        field(11; "Max Days Per Year"; Decimal)
        {
            Caption = 'Max Days Per Year';
        }

        field(12; "Allow Carry Forward"; Boolean) { }

        field(13; "Allow Half Day"; Boolean) { }
        field(14; "Leave Componant"; Code[20])
        {
            TableRelation = "Leave Component".Code;
        }
    }


    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}