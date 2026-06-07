page 33066422 "Salary Payment Card"
{
    PageType = Card;
    SourceTable = "Salary Payment Header";
    ApplicationArea = All;
    Caption = 'Salary Payment';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Payment No."; Rec."Payment No.")
                {
                    Editable = false;
                }

                field("Salary Cycle Code"; Rec."Salary Cycle Code") { Enabled = Rec.Status <> Rec.Status::Posted; }

                field("Posting Date"; Rec."Posting Date") { Enabled = Rec.Status <> Rec.Status::Posted; }

                field("Bank Account No."; Rec."Bank Account No.") { Enabled = Rec.Status <> Rec.Status::Posted; }

                field(Status; Rec.Status)
                {
                    Editable = false;
                }
            }

            group(Summary)
            {
                field("Total Employees"; Rec."Total Employees")
                {
                    Editable = false;
                }

                field("Total Amount"; Rec."Total Amount")
                {
                    Editable = false;
                }
            }

            part(Lines; "Salary Payment Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Payment No." = FIELD("Payment No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Calculate)
            {
                Caption = 'Calculate';
                Image = Calculate;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    SalaryPaymentCU: Codeunit "Salary Payment";
                begin
                    SalaryPaymentCU.CalculateSalaryPayment(Rec);
                    CurrPage.Update();
                end;
            }

            action(PostPayment)
            {
                Caption = 'Post Payment';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    SalaryPaymentCU: Codeunit "Salary Payment";
                begin
                    SalaryPaymentCU.PostSalaryPayment(Rec);
                    CurrPage.Update();
                end;
            }
        }
    }
}