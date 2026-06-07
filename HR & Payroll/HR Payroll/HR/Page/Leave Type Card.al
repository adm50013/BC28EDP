page 33066386 "Leave Type Card"
{
    PageType = Card;
    SourceTable = "Leave Type";
    Caption = 'Leave Type';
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

            group("Leave Rules")
            {
                Caption = 'Leave Rules';

                // field("Paid"; Rec."Paid")
                // {
                //     ApplicationArea = All;
                // }
                field("Leave Componant"; Rec."Leave Componant") { }

                field("Max Days Per Year"; Rec."Max Days Per Year")
                {
                    ApplicationArea = All;
                }

                field("Allow Carry Forward"; Rec."Allow Carry Forward")
                {
                    ApplicationArea = All;
                }

                field("Allow Half Day"; Rec."Allow Half Day")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}