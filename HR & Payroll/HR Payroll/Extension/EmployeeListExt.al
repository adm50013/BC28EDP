pageextension 33066360 EmployeeListExt extends "Employee List"
{
    layout
    {
        // Add changes to page layout here
        modify("First Name")
        {
            Visible = false;
        }
        modify("Middle Name")
        {
            Visible = false;
        }
        modify("Last Name")
        {
            Visible = false;
        }
        modify("Search Name")
        {
            Visible = false;
        }
        modify(Comment)
        {
            Visible = false;
        }
        modify("Balance (LCY)")
        {
            Visible = false;
        }
        modify("Phone No.")
        {
            Visible = false;
        }
        addafter("No.")
        {
            field("Full Name"; Rec."Full Name")
            {
                ApplicationArea = all;
            }
            field("EMail"; Rec."E-Mail") { ApplicationArea = all; }
            field("Phone No"; Rec."Phone No.") { ApplicationArea = all; }
            field("HR Group Code"; Rec."HR Group Code") { ApplicationArea = all; Editable = false; }
            field("Leave Group Code"; Rec."Leave Group Code") { ApplicationArea = all; Editable = false; }
            field("PF Applicable"; Rec."PF Applicable") { ApplicationArea = all; }
            field("ESI Applicable"; Rec."ESI Applicable") { ApplicationArea = all; }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}