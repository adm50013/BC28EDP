page 33066117 "Building Master Card"
{
    PageType = Card;
    SourceTable = "Building Master";
    ApplicationArea = All;
    Caption = 'Building Master Card';

    layout
    {
        area(content)
        {
            group(General)
            {
                // field("Campus Code"; Rec."Campus Code")
                // {
                //     ApplicationArea = All;
                // }
                field("Building Code"; Rec."Building Code")
                {
                    ApplicationArea = All;
                }
                field("Building Name"; Rec."Building Name")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}