Create a draw.io AWS architecture diagram based on the following description:

$ARGUMENTS

## Output Format
Generate a single `.drawio` file with valid XML format. Save it to the current working directory.

## draw.io XML Structure
```xml
<mxfile host="app.diagrams.net" modified="2024-01-01T00:00:00.000Z" agent="Claude">
  <diagram name="AWS Architecture" id="aws-arch-diagram">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1100" pageHeight="850" math="0" shadow="0">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>
        <!-- Arrows first (drawn behind), then groups, then icons -->
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

## AWS Service Icon Style

Base template for all service icons:
```
sketch=0;outlineConnect=0;fontColor=#232F3E;gradientDirection=north;strokeColor=#ffffff;fillColor={FILL};gradientColor={GRADIENT};dashed=0;verticalLabelPosition=bottom;verticalAlign=top;align=center;html=1;fontSize=12;fontStyle=0;aspect=fixed;shape=mxgraph.aws4.resourceIcon;resIcon=mxgraph.aws4.{SERVICE};
```

### Service Color Map

| Category | FILL | GRADIENT | Services (resIcon values) |
|----------|------|----------|---------------------------|
| Compute | #D05C17 | #F78E04 | `lambda`, `ec2`, `ecs`, `fargate` |
| Storage | #277116 | #60A337 | `s3`, `ebs` |
| Database | #3334B9 | #4D72F3 | `dynamodb`, `rds`, `aurora`, `elasticache` |
| Networking | #5A30B5 | #945DF2 | `api_gateway`, `cloudfront`, `route_53`, `elastic_load_balancing`, `vpc` |
| Security | #DD344C | #FF4F8B | `cognito`, `iam`, `kms` |
| Integration | #E7157B | #FF4F8B | `sqs`, `sns`, `eventbridge`, `step_functions` |
| Management | #E7157B | #FF4F8B | `cloudwatch`, `cloudtrail` |

Standard icon size: `width="78" height="78"`

## AWS Group Container Styles

### AWS Cloud (outermost)
```
sketch=0;outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_aws_cloud_alt;strokeColor=#232F3E;fillColor=none;verticalAlign=top;align=left;spacingLeft=30;fontColor=#232F3E;dashed=0;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;
```

### Region
```
sketch=0;outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_region;strokeColor=#147EBA;fillColor=none;verticalAlign=top;align=left;spacingLeft=30;fontColor=#147EBA;dashed=1;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;
```

### VPC
```
sketch=0;outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_vpc2;strokeColor=#8C4FFF;fillColor=none;verticalAlign=top;align=left;spacingLeft=30;fontColor=#AAB7B8;dashed=0;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;
```

### Public Subnet (green background)
```
sketch=0;outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_security_group;strokeColor=#7AA116;fillColor=#E9F3E6;verticalAlign=top;align=left;spacingLeft=30;fontColor=#248814;dashed=0;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;
```

### Private Subnet (blue background)
```
sketch=0;outlineConnect=0;gradientColor=none;html=1;whiteSpace=wrap;fontSize=12;fontStyle=0;shape=mxgraph.aws4.group;grIcon=mxgraph.aws4.group_security_group;strokeColor=#147EBA;fillColor=#E6F2F8;verticalAlign=top;align=left;spacingLeft=30;fontColor=#147EBA;dashed=0;container=1;pointerEvents=0;collapsible=0;recursiveResize=0;
```

## Connection Arrow Styles

### Solid Arrow (synchronous/request flow)
```
edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#545B64;strokeWidth=2;endArrow=classic;endFill=1;
```

### Dashed Arrow (asynchronous/data flow)
```
edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeColor=#545B64;strokeWidth=2;dashed=1;endArrow=classic;endFill=1;
```

## Layout Guidelines

1. **Drawing Order (z-index)**: XML order determines layer. Place arrows FIRST in XML (drawn behind icons)
2. **Icon Size**: Use 78x78 pixels for standard service icons
3. **Spacing**: Minimum 40px between icons horizontally, 60px vertically
4. **Japanese Text Width**: Allow ~35px per Japanese character for labels
5. **Arrow Clearance**: Keep minimum 20px distance from labels to arrows
6. **Group Nesting**: AWS Cloud > Region > VPC > Subnet (set parent attribute correctly)
7. **Grid Alignment**: Position icons at multiples of 10 (gridSize)

## mxCell Structure

### Icon Example
```xml
<mxCell id="lambda-1" value="Lambda" style="[STYLE_STRING]" vertex="1" parent="1">
  <mxGeometry x="200" y="200" width="78" height="78" as="geometry"/>
</mxCell>
```

### Group Example
```xml
<mxCell id="vpc-1" value="VPC" style="[GROUP_STYLE]" vertex="1" parent="1">
  <mxGeometry x="100" y="100" width="400" height="300" as="geometry"/>
</mxCell>
```

### Arrow Example
```xml
<mxCell id="arrow-1" value="" style="[ARROW_STYLE]" edge="1" parent="1" source="lambda-1" target="dynamodb-1">
  <mxGeometry relative="1" as="geometry"/>
</mxCell>
```

## Important Notes

- Generate unique IDs for each mxCell (use descriptive names like `lambda-1`, `s3-bucket`, `vpc-main`)
- Set `parent` attribute correctly for nested elements inside groups
- For services not in the table above, use the same pattern: `resIcon=mxgraph.aws4.{service_name}` with appropriate category colors
- Include `value` attribute for labels (displayed below icons)
- File name should reflect the architecture (e.g., `serverless-api.drawio`)
