<p:library xmlns:p="http://www.w3.org/ns/xproc"
 xmlns:xs="http://www.w3.org/2001/XMLSchema"
 xmlns:map="http://www.w3.org/2005/xpath-functions/map"
 xmlns:xmeta="https://www.daliboris.cz/ns/xproc/meta/1.0"
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 version="3.0">

 <p:documentation>
  <xhtml:section>
   <xhtml:h1>Steps that read and generate XProc code</xhtml:h1>
  </xhtml:section>
 </p:documentation>

 <p:declare-step type="xmeta:generate-chains">
  <p:documentation>
   <xhtml:section>
    <xhtml:h2>Generates or checks a library with chains of stylesheets</xhtml:h2>
    <xhtml:p>For each step of the source library with p:when test="$debug" and a call of [step]-chain in p:otherwise,
     the target library gets a step that runs the same stylesheets in one transformation.</xhtml:p>
    <xhtml:p>With check=true nothing is written and the step fails with xmeta:chains-out-of-date if the stored
     library differs from what would be generated.</xhtml:p>
   </xhtml:section>
  </p:documentation>

  <p:output port="result" primary="true" />

  <!-- the source library -->
  <p:option name="source" as="xs:string" required="true" />
  <!-- the generated library, relative to the source library -->
  <p:option name="target" as="xs:string" required="true" />
  <!-- transform-chain.xsl, relative to the source library; it becomes @href in the generated library -->
  <p:option name="chain-stylesheet-href" as="xs:string" required="true" />
  <p:option name="check" as="xs:boolean" required="true" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

  <p:variable name="source-uri" as="xs:anyURI" select="resolve-uri($source, $base-uri)" />
  <p:variable name="target-uri" as="xs:anyURI" select="resolve-uri($target, $source-uri)" />

  <p:load href="{$source-uri}" />
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/transform-chains-generate.xsl" />
   <p:with-option name="parameters" select="map {'chain-stylesheet-href' : $chain-stylesheet-href}" />
  </p:xslt>
  <p:choose>
   <p:when test="$check">
    <!-- elements with their attributes; the indentation and the order of attributes do not matter -->
    <p:variable name="current" as="xs:boolean" select="doc-available($target-uri) and count(distinct-values(
     (/, doc($target-uri)) ! string-join(.//* ! string-join((name(), sort(@* ! (name() || '=' || normalize-space(.)))), ' '), '|'))) eq 1" />
    <p:if test="not($current)">
     <p:error code="xmeta:chains-out-of-date">
      <p:with-input>
       <p:inline exclude-inline-prefixes="#all"><xmeta:error source="{$source-uri}" target="{$target-uri}"><xmeta:message>{$target-uri} does not match {$source-uri}; generate it again.</xmeta:message></xmeta:error></p:inline>
      </p:with-input>
     </p:error>
    </p:if>
   </p:when>
   <p:otherwise>
    <p:store href="{$target-uri}" serialization="map {'indent' : true()}" message="Storing {$target-uri}" />
   </p:otherwise>
  </p:choose>
  <p:identity>
   <p:with-input><p:inline exclude-inline-prefixes="#all"><xmeta:library href="{$target-uri}" status="{if ($check) then 'up to date' else 'generated'}" /></p:inline></p:with-input>
  </p:identity>
 </p:declare-step>

</p:library>
