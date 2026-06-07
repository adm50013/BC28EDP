page 33066394 "Leave Component Card"
{
    PageType = Card;
    SourceTable = "Leave Component";
    Caption = 'Leave Component';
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

            group("Behavior")
            {
                Caption = 'Behavior';

                field("Paid"; Rec."Paid")
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        SetDeductionEditable();
                    end;
                }

                field("Affects Salary"; Rec."Affects Salary")
                {
                    ApplicationArea = All;
                }

                field("Deduction Type"; Rec."Deduction Type")
                {
                    ApplicationArea = All;
                    Editable = Editablerec;
                }
            }
        }
    }
    var
        Editablerec: Boolean;


    trigger OnAfterGetRecord()
    begin
        SetDeductionEditable();
    end;

    local procedure SetDeductionEditable()
    begin
        if Rec.Paid then begin
            Editablerec := false;
            Rec."Deduction Type" := Rec."Deduction Type"::None;
        end else
            Editablerec := true;
    end;
}