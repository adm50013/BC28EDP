page 33066387 "Leave Type List"
{
    PageType = List;
    SourceTable = "Leave Type";
    Caption = 'Leave Types';
    ApplicationArea = All;
    CardPageId = "Leave Type Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
                // field("Paid"; Rec."Paid") { }
                field("Leave Componant"; Rec."Leave Componant") { }
                field("Max Days Per Year"; Rec."Max Days Per Year") { }
            }
        }
    }
}