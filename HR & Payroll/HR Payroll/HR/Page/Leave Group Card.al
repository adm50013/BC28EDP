page 33066388 "Leave Group Card"
{
    PageType = Document;
    SourceTable = "Leave Group";
    Caption = 'Leave Group';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                }

                field("Description"; Rec."Description")
                {
                    ApplicationArea = All;
                }
            }

            part(Lines; "Leave Group Line Subpage")
            {
                SubPageLink = "Leave Group Code" = field("Code");
                ApplicationArea = All;
            }
        }
    }
}