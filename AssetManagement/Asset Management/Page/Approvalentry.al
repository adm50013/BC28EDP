pageextension 33066112 ApprovalEntryExt extends "Approval Entries"
{
    layout
    {
        // Add changes to page layout here
        addafter("Approver ID")
        {
            field("Pending Approvals"; Rec."Pending Approvals") { ApplicationArea = all; }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}