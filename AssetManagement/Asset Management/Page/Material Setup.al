page 33066129 "Material Setup"
{
    PageType = Card;
    SourceTable = "Material Setup";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Item Journal Template"; Rec."Item Journal Template") { }
                field("Item Journal Batch"; Rec."Item Journal Batch") { }
                field("Material Indent Nos."; Rec."Material Indent Nos.") { }
                field("Gen Journal Template"; Rec."Gen Journal Template") { }
                field("Gen Journal Batch"; Rec."Gen Journal Batch") { }
                field("Material Issue Nos."; Rec."Material Issue Nos.") { }
                field("Purchase Indent Nos."; Rec."Purchase Indent Nos.") { }
                field("Gen. Bus. Posting Group"; Rec."Gen. Bus. Posting Group") { }
                field("M-Indent Approval Required"; Rec."M-Indent Approval Required") { }
                field("P-Indent Approval Required"; Rec."P-Indent Approval Required") { }

            }
            group("Fixed Asset")
            {
                field("FA Journal Template"; Rec."FA Journal Template") { }
                field("FA Journal Batch"; Rec."FA Journal Batch") { }
                field("FA Clearing Account"; Rec."FA Clearing Account") { }
                field("Default FA Class Code"; Rec."FA Class Code") { }
                field("Default FA Subclass Code"; Rec."FA Subclass Code") { }
                field("Default Depreciation Book"; Rec."Default Depreciation Book") { }
                field("Default FA Posting Group"; Rec."FA Posting Group") { }
            }
        }
    }

    // trigger OnOpenPage()
    // begin
    //     if not Rec.Get('SETUP') then begin
    //         Rec.Init();
    //         Rec."Primary Key" := 'SETUP';
    //         Rec.Insert();
    //     end;
    // end;
}