page 33066389 "Leave Group Line Subpage"
{
    PageType = ListPart;
    SourceTable = "Leave Group Line";
    Caption = 'Leave Group Lines';
    ApplicationArea = All;


    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Leave Type"; Rec."Leave Type")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        LeaveType: Record "Leave Type";
                    begin
                        if LeaveType.Get(Rec."Leave Type") then begin
                            // Auto default values from Leave Type
                            if Rec."Max Days" = 0 then
                                Rec."Max Days" := LeaveType."Max Days Per Year";

                            Rec."Carry Forward" := LeaveType."Allow Carry Forward";
                        end;
                    end;
                }

                field("Max Days"; Rec."Max Days")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Carry Forward"; Rec."Carry Forward")
                {
                    ApplicationArea = All;
                    Editable = false;
                }

                field("Encashment Allowed"; Rec."Encashment Allowed")
                {
                    ApplicationArea = All;

                }
            }
        }
    }

    // trigger OnNewRecord(BelowxRec: Boolean)
    // begin
    //     // Ensure header link is always applied
    //     Rec."Leave Group Code" := Rec.GetFilter("Leave Group Code");
    // end;

    // trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    // var
    //     Line: Record "Leave Group Line";
    // begin
    //     // Prevent duplicate Leave Type in same group
    //     Line.SetRange("Leave Group Code", Rec."Leave Group Code");
    //     Line.SetRange("Leave Type", Rec."Leave Type");

    //     if Line.FindFirst() then
    //         Error('Leave Type %1 already exists in this group', Rec."Leave Type");

    //     exit(true);
    // end;
}