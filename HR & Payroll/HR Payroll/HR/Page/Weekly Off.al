page 33066366 "Weekly Off"
{
    PageType = Document;
    SourceTable = "Weekly Off";
    Caption = 'Weekly Off';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
                field("Day"; Rec."Day") { }
                field("Week Type"; Rec."Week Type") { }
                field("Off Type"; Rec."Off Type") { }
            }

            part(Applicability; "Weekly Off Applicabil Subpage")
            {
                SubPageLink = "Weekly Off Code" = field("Code");
            }
        }
    }

}