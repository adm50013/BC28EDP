table 33066363 "Weekly Off"
{
    Caption = 'Weekly Off';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            //   TableRelation = "HR Group".Code;
        }

        field(2; "Description"; Text[100]) { }

        field(10; "Day"; Enum "Day of Week") { }

        field(11; "Week Type"; Enum "Week Type")
        {
            // All / 1st / 2nd / 3rd / 4th / 5th
        }

        field(12; "Off Type"; Enum "Off Type")
        {
            // Full Day / First Half / Second Half
        }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}