page 33066364 "Holiday Master"
{
    PageType = Document;
    SourceTable = "Holiday Master";
    Caption = 'Holiday Master';
    ApplicationArea = all;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { }
                field("Description"; Rec."Description") { }
                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }
                field("Type"; Rec."Type") { }
            }

            part(Applicability; "Holiday Applicability Subpage")
            {
                SubPageLink = "Holiday Code" = field("Code");
            }
        }
    }
}