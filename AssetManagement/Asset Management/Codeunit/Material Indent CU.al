codeunit 33066111 "Material Indent CU"
{
    procedure CheckStock(var IndentHeader: Record "Material Indent Header")
    var
        IndentLine: Record "Material Indent Line";
        Item: Record Item;
        AvailableQty: Decimal;
        PendingQty: Decimal;
    begin
        IndentLine.SetRange("Document No.", IndentHeader."No.");

        if IndentLine.FindSet() then
            repeat
                if Item.Get(IndentLine."Item No.") then begin

                    Item.CalcFields(Inventory);
                    AvailableQty := Item.Inventory;

                    // 🔥 Calculate Pending
                    PendingQty := IndentLine.Quantity - IndentLine."Issued Quantity";

                    IndentLine."Available Quantity" := AvailableQty;

                    if AvailableQty >= PendingQty then begin
                        IndentLine."Shortage Quantity" := 0;
                    end else begin
                        IndentLine."Shortage Quantity" :=
                            PendingQty - AvailableQty;
                    end;

                    IndentLine.Modify();
                end;

            until IndentLine.Next() = 0;
    end;

    procedure CreateMaterialIssue(
     var IndentHeader: Record "Material Indent Header";
     var IssueHeader: Record "Material Issue Header";
     var PurchHeader: Record "Purchase Indent Header")
    var
        IssueLine: Record "Material Issue Line";
        IndentLine: Record "Material Indent Line";
        PurchLine: Record "Purchase Indent Line";

        LineNo: Integer;
        PurchLineNo: Integer;
        PurchCreated: Boolean;
        HasIssueLine: Boolean;

        PendingQty: Decimal;
        IssueQty: Decimal;
    begin
        LineNo := 10000;
        PurchLineNo := 10000;
        PurchCreated := false;
        HasIssueLine := false;

        IndentLine.SetRange("Document No.", IndentHeader."No.");

        if IndentLine.FindSet() then
            repeat
                IndentLine.CalcFields("Available Quantity");

                PendingQty := IndentLine.Quantity - IndentLine."Issued Quantity";

                // if PendingQty <= 0 then
                //     continue;
                if PendingQty > 0 then begin
                    // 🔹 ISSUE PART
                    if IndentLine."Available Quantity" > 0 then begin

                        IssueQty := IndentLine."Available Quantity";

                        if PendingQty < IssueQty then
                            IssueQty := PendingQty;

                        // 🔥 Create header ONLY once when first line found
                        if not HasIssueLine then begin
                            IssueHeader.Init();
                            //  IssueHeader."No." := GetNextNo('M-ISS');
                            IssueHeader."Indent No." := IndentHeader."No.";
                            IssueHeader."Issue Date" := Today();
                            IssueHeader."Issued To" := IndentHeader."Requester ID";
                            IssueHeader."Department Code" := IndentHeader."Department Code";
                            IssueHeader.Remarks := IndentHeader.Remarks;
                            IssueHeader.Insert(true);

                            HasIssueLine := true;
                        end;

                        IssueLine.Init();
                        IssueLine."Document No." := IssueHeader."No.";
                        IssueLine."Line No." := LineNo;
                        IssueLine."Item No." := IndentLine."Item No.";
                        IssueLine.Specification := IndentLine.Specification;
                        IssueLine.Quantity := IssueQty;
                        IssueLine."Indent No." := IndentHeader."No.";
                        IssueLine."Indent Line No." := IndentLine."Line No.";
                        IssueLine.Insert();

                        LineNo += 10000;
                    end;

                    // 🔹 PURCHASE PART
                    if PendingQty > IndentLine."Available Quantity" then begin

                        if not PurchCreated then begin
                            PurchHeader.Init();
                            PurchHeader."Indent No." := IndentHeader."No.";
                            PurchHeader.Remarks := IndentHeader.Remarks;
                            PurchHeader."Date" := Today();
                            PurchHeader.Insert(true);
                            PurchCreated := true;
                        end;

                        PurchLine.Init();
                        PurchLine."Document No." := PurchHeader."No.";
                        PurchLine."Line No." := PurchLineNo;
                        PurchLine.Specification := IndentLine.Specification;
                        PurchLine.Validate("Item No.", IndentLine."Item No.");
                        PurchLine.Quantity := PendingQty - IndentLine."Available Quantity";
                        PurchLine."Indent No." := IndentHeader."No.";
                        PurchLine."Indent Line No." := IndentLine."Line No.";
                        PurchLine.Insert();

                        PurchLineNo += 10000;
                    end;

                end;
            until IndentLine.Next() = 0;

        // 🔥 FINAL VALIDATION
        if not HasIssueLine and not PurchCreated then
            Error('Nothing to process.');

        // 🔹 Messages
        if HasIssueLine and PurchCreated then
            Message('Issue %1 and Purchase %2 created.', IssueHeader."No.", PurchHeader."No.")
        else
            if HasIssueLine then
                Message('Issue %1 created.', IssueHeader."No.")
            else
                Message('Purchase %1 created.', PurchHeader."No.");
    end;

    procedure CreateFixedAsset(ItemNo: Code[20]; Description: Text[100]): Code[20]
    var
        FA: Record "Fixed Asset";
        NoSeriesMgt: Codeunit "No. Series";
        FASetup: Record "FA Setup";
    begin
        FASetup.Get();

        FA.Init();
        FA."No." := NoSeriesMgt.GetNextNo(FASetup."Fixed Asset Nos.", Today(), true);
        FA.Description := Description;
        FA.Insert();

        exit(FA."No.");
    end;

    procedure PostIssue(var IssueHeader: Record "Material Issue Header")
    var
        IssueLine: Record "Material Issue Line";
        Item: Record Item;
        ItemJnlLine: Record "Item Journal Line";
        FA_No: Code[20];
    begin
        IssueLine.SetRange("Document No.", IssueHeader."No.");

        if IssueLine.FindSet() then
            repeat
                if Item.Get(IssueLine."Item No.") then begin

                    if Item."Is Asset" then begin
                        // Create Fixed Asset
                        FA_No := CreateFixedAsset(Item."No.", Item.Description);

                        Message('Asset Created: %1', FA_No);

                    end else begin
                        // Post Item Journal (Consumption)

                        ItemJnlLine.Init();
                        ItemJnlLine."Item No." := Item."No.";
                        ItemJnlLine.Quantity := -IssueLine.Quantity;
                        ItemJnlLine.Insert(true);
                    end;
                end;

            until IssueLine.Next() = 0;

        IssueHeader.Status := IssueHeader.Status::Posted;
        IssueHeader.Modify();

        Message('Material Issue Posted.');
    end;

    procedure GetNextNo(Prefix: Code[10]): Code[20]
    begin
        exit(Prefix + Format(CurrentDateTime, 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));
    end;


    procedure ConvertToPurchaseOrder(var PurchIndentHeader: Record "Purchase Indent Header")
    var
        PurchHeader: Record "Purchase Header";
        PurchLine: Record "Purchase Line";
        IndentLine: Record "Purchase Indent Line";
        LineNo: Integer;
    begin
        // 🔴 VALIDATIONS
        // if PurchIndentHeader.Status <> PurchIndentHeader.Status::Approved then
        //     Error('Indent must be approved.');

        if PurchIndentHeader."Vendor No." = '' then
            Error('Vendor must be selected.');

        if PurchIndentHeader.Status = PurchIndentHeader.Status::Converted then
            Error('Already converted.');

        // 🔹 CREATE PURCHASE ORDER HEADER
        PurchHeader.Init();
        PurchHeader."Document Type" := PurchHeader."Document Type"::Order;
        PurchHeader.Insert(true);

        // 🔥 Vendor assignment
        PurchHeader.Validate("Buy-from Vendor No.", PurchIndentHeader."Vendor No.");
        PurchHeader.Modify();

        LineNo := 10000;

        // 🔹 CREATE LINES
        IndentLine.SetRange("Document No.", PurchIndentHeader."No.");

        if IndentLine.FindSet() then
            repeat
                PurchLine.Init();
                PurchLine."Document Type" := PurchHeader."Document Type";
                PurchLine."Document No." := PurchHeader."No.";
                PurchLine."Line No." := LineNo;
                // PurchLine."Description 2" := IndentLine.Specification;
                PurchLine.Type := PurchLine.Type::Item;
                PurchLine.Validate("No.", IndentLine."Item No.");
                PurchLine.Validate(Quantity, IndentLine.Quantity);

                PurchLine.Insert(true);

                LineNo += 10000;

                // 🔹 2. SPECIFICATION COMMENT LINE
                if IndentLine.Specification <> '' then begin

                    AddSpecificationLines(PurchLine, PurchHeader."Document Type", PurchHeader."No.", LineNo, IndentLine.Specification);
                end;


            until IndentLine.Next() = 0;

        // 🔹 UPDATE STATUS
        PurchIndentHeader.Status := PurchIndentHeader.Status::Converted;
        PurchIndentHeader.Modify();

        Message('Purchase Order %1 created successfully.', PurchHeader."No.");
    end;

    local procedure AddSpecificationLines(
    var PurchLine: Record "Purchase Line";
    DocType: Enum "Purchase Document Type";
    DocNo: Code[20];
    var LineNo: Integer;
    Spec: Text)
    var
        Chunk: Text[100];
        MaxLen: Integer;
        IsFirstLine: Boolean;
    begin
        MaxLen := MaxStrLen(PurchLine.Description) - 15;
        IsFirstLine := true;

        while StrLen(Spec) > 0 do begin
            Chunk := CopyStr(Spec, 1, MaxLen);
            Spec := CopyStr(Spec, MaxLen + 1);

            PurchLine.Init();
            PurchLine."Document Type" := DocType;
            PurchLine."Document No." := DocNo;
            PurchLine."Line No." := LineNo;
            PurchLine.Type := PurchLine.Type::" ";

            if IsFirstLine then begin
                PurchLine.Description := 'Specification: ' + Chunk;
                IsFirstLine := false;
            end else begin
                PurchLine.Description := '               ' + Chunk; // indentation
            end;

            PurchLine.Insert(true);

            LineNo += 10000;
        end;
    end;
}
