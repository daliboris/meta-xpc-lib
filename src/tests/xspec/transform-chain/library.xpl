<?xml version="1.0" encoding="UTF-8"?>
<!-- Test fixture: a library from which transform-chains-generate.xsl makes chains -->
<p:library xmlns:p="http://www.w3.org/ns/xproc" xmlns:t="urn:test" xmlns:xmeta="https://www.daliboris.cz/ns/xproc/meta/1.0" xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0" version="3.0">
 <p:declare-step type="t:step">
  <p:choose>
   <p:when test="$debug">
    <p:xslt><p:with-input port="stylesheet" href="append.xsl"/></p:xslt>
    <xlog:store step="5"/>
    <p:xslt use-when="false()"><p:with-input port="stylesheet" href="off.xsl"/></p:xslt>
    <p:xslt name="second">
     <p:with-input port="stylesheet" href="append.xsl"/>
     <p:with-option name="parameters" select="map {'text' : 'x'}"/>
    </p:xslt>
   </p:when>
   <p:otherwise><t:step-chain/></p:otherwise>
  </p:choose>
 </p:declare-step>
 <p:declare-step type="t:mapped">
  <p:choose>
   <p:when test="$debug">
    <p:xslt><p:with-input port="stylesheet" href="append.xsl"/></p:xslt>
    <p:xslt><p:with-input port="stylesheet" href="character-map-imported.xsl"/></p:xslt>
   </p:when>
   <p:otherwise><t:mapped-chain/></p:otherwise>
  </p:choose>
 </p:declare-step>
 <!-- calls of other steps of this library: one with a chain of its own, one without -->
 <p:declare-step type="t:calling">
  <p:choose>
   <p:when test="$debug">
    <p:xslt><p:with-input port="stylesheet" href="first.xsl"/></p:xslt>
    <t:step debug-path="{$debug-path}"/>
    <t:linear/>
    <p:xslt><p:with-input port="stylesheet" href="last.xsl"/></p:xslt>
   </p:when>
   <p:otherwise><t:calling-chain/></p:otherwise>
  </p:choose>
 </p:declare-step>
 <p:declare-step type="t:linear">
  <p:input port="source"/>
  <p:output port="result"/>
  <p:option name="debug-path"/>
  <p:variable name="debug" select="$debug-path || '' ne ''"/>
  <p:xslt><p:with-input port="stylesheet" href="linear.xsl"/></p:xslt>
 </p:declare-step>
 <!-- the second and the third stylesheet run on parts of the document -->
 <p:declare-step type="t:divided">
  <p:choose>
   <p:when test="$debug">
    <p:xslt><p:with-input port="stylesheet" href="first.xsl"/></p:xslt>
    <p:xslt xmeta:split="split.xsl"><p:with-input port="stylesheet" href="append.xsl"/></p:xslt>
    <p:xslt xmeta:merge="merge.xsl"><p:with-input port="stylesheet" href="linear.xsl"/></p:xslt>
    <p:xslt><p:with-input port="stylesheet" href="last.xsl"/></p:xslt>
   </p:when>
   <p:otherwise><t:divided-chain parts="{$parts}"/></p:otherwise>
  </p:choose>
 </p:declare-step>
 <p:declare-step type="t:without-chain"><p:identity/></p:declare-step>
</p:library>
