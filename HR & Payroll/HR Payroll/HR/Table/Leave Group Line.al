table 33066380 "Leave Group Line"
{
    Caption = 'Leave Group Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Leave Group Code"; Code[20])
        {
            // TableRelation = "Leave Group";
        }

        field(2; "Leave Type"; Code[20])
        {
            TableRelation = "Leave Type";
            trigger OnValidate()
            var
                LeaveType: Record "Leave Type";
            begin
                if LeaveType.Get("Leave Type") then begin
                    if "Max Days" = 0 then
                        "Max Days" := LeaveType."Max Days Per Year";

                    "Carry Forward" := LeaveType."Allow Carry Forward";
                end;
            end;
        }

        field(3; "Max Days"; Decimal)
        {
            Caption = 'Allowed Days';
        }

        field(4; "Carry Forward"; Boolean) { }

        field(5; "Encashment Allowed"; Boolean) { }

    }

    keys
    {
        key(PK; "Leave Group Code", "Leave Type")
        {
            Clustered = true;
        }
    }
    var

    // trigger OnInsert()
    // var
    //     Line: Record "Leave Group Line";
    // begin
    //     Line.SetRange("Leave Group Code", "Leave Group Code");
    //     Line.SetRange("Leave Type", "Leave Type");

    //     if Line.FindFirst() then
    //         Error('Leave Type %1 already exists in this group', "Leave Type");
    // end;
}