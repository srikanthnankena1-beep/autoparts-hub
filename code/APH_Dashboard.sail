a!localVariables(
  local!manufacturerCount: a!queryRecordType(
    recordType: recordType!APH_Manufacturer,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!productCount: a!queryRecordType(
    recordType: recordType!APH_Product,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!lowStockCount: a!queryRecordType(
    recordType: recordType!APH_Product,
    filters: a!queryLogicalExpression(
      operator: "AND",
      filters: {
        a!queryFilter(
          field: recordType!APH_Product.fields.stock_quantity,
          operator: ">",
          value: 0
        ),
        a!queryFilter(
          field: recordType!APH_Product.fields.stock_quantity,
          operator: "<",
          value: 3
        )
      }
    ),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!outOfStockCount: a!queryRecordType(
    recordType: recordType!APH_Product,
    filters: a!queryFilter(
      field: recordType!APH_Product.fields.stock_quantity,
      operator: "=",
      value: 0
    ),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  {
    a!richTextDisplayField(
      value: {
        a!richTextItem(
          text: "AutoParts Hub Dashboard",
          size: "LARGE",
          style: "STRONG"
        ),
        a!richTextItem(
          text: "Find the Right Parts for Every Drive.",
          size: "MEDIUM"
        )
      }
    ),
    a!columnsLayout(
      columns: {
        a!columnLayout(
          contents: {
            a!cardLayout(
              contents: {
                a!richTextDisplayField(
                  value: {
                    a!richTextItem(
                      text: "Total Manufacturers",
                      size: "MEDIUM",
                      style: "STRONG"
                    ),
                    a!richTextItem(
                      text: tostring(local!manufacturerCount),
                      size: "LARGE",
                      style: "STRONG"
                    )
                  }
                )
              }
            )
          }
        ),
        a!columnLayout(
          contents: {
            a!cardLayout(
              contents: {
                a!richTextDisplayField(
                  value: {
                    a!richTextItem(
                      text: "Total Products",
                      size: "MEDIUM",
                      style: "STRONG"
                    ),
                    a!richTextItem(
                      text: tostring(local!productCount),
                      size: "LARGE",
                      style: "STRONG"
                    )
                  }
                )
              }
            )
          }
        ),
        a!columnLayout(
          contents: {
            a!cardLayout(
              contents: {
                a!richTextDisplayField(
                  value: {
                    a!richTextItem(
                      text: "Low Stock Products",
                      size: "MEDIUM",
                      style: "STRONG"
                    ),
                    a!richTextItem(
                      text: tostring(local!lowStockCount),
                      size: "LARGE",
                      style: "STRONG"
                    )
                  }
                )
              }
            )
          }
        ),
        a!columnLayout(
          contents: {
            a!cardLayout(
              contents: {
                a!richTextDisplayField(
                  value: {
                    a!richTextItem(
                      text: "Out of Stock Products",
                      size: "MEDIUM",
                      style: "STRONG"
                    ),
                    a!richTextItem(
                      text: tostring(local!outOfStockCount),
                      size: "LARGE",
                      style: "STRONG"
                    )
                  }
                )
              }
            )
          }
        )
      }
    )
  }
)
