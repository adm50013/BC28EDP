page 33066403 "Statutory Payment Card"
{
    PageType = Card;
    SourceTable = "Statutory Payment Header";
    ApplicationArea = All;
    Caption = 'PF / ESI Payment';
    UsageCategory = Administration;


    layout
    {
        area(content)
        {
            group(General)
            {
                field("Payment No."; Rec."Payment No.") { }
                field("Statutory Cycle Code"; Rec."Statutory Cycle Code") { Editable = Rec.Status <> Rec.Status::Posted; }

                field("Statutory Type"; Rec."Statutory Type") { Editable = Rec.Status <> Rec.Status::Posted; }
                field("Posting Date"; Rec."Posting Date") { Editable = Rec.Status <> Rec.Status::Posted; }

                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }
                field(Month; Rec.Month) { Editable = false; }
                field(Year; Rec.Year) { Editable = false; }
                field("Bank Account"; Rec."Bank Account") { Editable = Rec.Status <> Rec.Status::Posted; }
                field(Status; Rec.Status) { StyleExpr = StatusStyle; }
            }

            group(Amounts)
            {
                field("Total Employee Contribution"; Rec."Total Employee Contribution") { }
                field("Total Employer Contribution"; Rec."Total Employer Contribution") { }
                field("Total Amount"; Rec."Total Amount") { }
            }
            part(Lines; "Staturory Payment Subform")
            {
                ApplicationArea = all;
                SubPageLink = "Payment No." = field("Payment No.");
            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Calculate")
            {
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                // end;
                trigger OnAction()
                var
                    //  PayrollLineDetils: Record "Payroll Line Detail";
                    StatutoryPaymentCU: Codeunit "Statutory Payment";

                begin
                    if rec.Status = Rec.Status::Posted then
                        Error('The Document has already Posted');
                    StatutoryPaymentCU.CalculateStatutoryPayment(Rec);
                    //  CalculateStatutoryPayment(Rec);

                end;
            }


            action("Post Payment")
            {
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    StatutoryPaymentCU: Codeunit "Statutory Payment";
                begin
                    // Dr PF Payable / ESI Payable
                    // Cr Bank
                    StatutoryPaymentCU.PostStatutoryPayment(Rec);
                end;
            }
        }
    }
    // procedure CalculateStatutoryPayment(var Header: Record "Statutory Payment Header")
    // var
    //     PayrollLineDetail: Record "Payroll Line Detail";
    //     StatutoryLine: Record "Statutory Payment Line";

    //     LineNo: Integer;

    //     EmployeeTotal: Decimal;
    //     EmployerTotal: Decimal;
    // begin

    //     Header.TestField("Statutory Cycle Code");
    //     Header.TestField("Statutory Type");

    //     // Delete existing lines
    //     StatutoryLine.Reset();
    //     StatutoryLine.SetRange("Payment No.", Header."Payment No.");
    //     StatutoryLine.DeleteAll();

    //     EmployeeTotal := 0;
    //     EmployerTotal := 0;
    //     LineNo := 0;

    //     PayrollLineDetail.Reset();
    //     PayrollLineDetail.SetRange("Salary Cycle Code", Header."Statutory Cycle Code");
    //     PayrollLineDetail.SetRange("Statutory Type", Header."Statutory Type");
    //     if PayrollLineDetail.FindSet() then
    //         repeat

    //             LineNo += 10000;

    //             StatutoryLine.Init();
    //             StatutoryLine."Payment No." := Header."Payment No.";
    //             StatutoryLine."Line No." := LineNo;
    //             StatutoryLine."Employee No." := PayrollLineDetail."Employee No.";
    //             StatutoryLine."Payroll No." := PayrollLineDetail."Payroll No.";
    //             StatutoryLine."Component Code" := PayrollLineDetail."Component Code";
    //             StatutoryLine."Statutory Type" := PayrollLineDetail."Statutory Type";

    //             case PayrollLineDetail.Type of

    //                 PayrollLineDetail.Type::Deduction:
    //                     begin
    //                         StatutoryLine.Type :=
    //                             StatutoryLine.Type::Deduction;

    //                         EmployeeTotal += PayrollLineDetail.Amount;
    //                     end;

    //                 PayrollLineDetail.Type::EmployerContribution:
    //                     begin
    //                         StatutoryLine.Type :=
    //                             StatutoryLine.Type::EmployerContribution;

    //                         EmployerTotal += PayrollLineDetail.Amount;
    //                     end;
    //             end;

    //             StatutoryLine.Amount := PayrollLineDetail.Amount;

    //             StatutoryLine.Insert();

    //         until PayrollLineDetail.Next() = 0;

    //     Header."Total Employee Contribution" := EmployeeTotal;
    //     Header."Total Employer Contribution" := EmployerTotal;
    //     Header."Total Amount" :=
    //         EmployeeTotal + EmployerTotal;

    //     Header.Status := Header.Status::Calculated;
    //     Header.Modify();
    // end;
    var
        StatusStyle: Text;



    trigger OnAfterGetRecord()
    begin


        if Rec.Status = Rec.Status::Posted then
            StatusStyle := 'Favorable'   // ✅ Green
        else
            StatusStyle := 'Unfavorable'; // ❌ Red

    end;
}