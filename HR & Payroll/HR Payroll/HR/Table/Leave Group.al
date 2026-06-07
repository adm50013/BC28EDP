table 33066371 "Leave Group"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Description"; Text[100]) { }
    }
    keys
    {
        key(key1; Code)
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    var
        LeaveGroupLineRec: Record "Leave Group Line";
    begin
        LeaveGroupLineRec.SetRange("Leave Group Code", Rec.Code);
        LeaveGroupLineRec.DeleteAll();
    end;


}