<?xml version="1.0" encoding="UTF-8"?>
<!-- Test fixture: a pipeline with options and a nested step -->
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc" xmlns:t="urn:test" version="3.0">
 <p:option name="chapters" values="('A', 'Ch', 'it''s')" select="'A'"/>
 <p:option name="letters" select="('B', &quot;C&quot;)"/>
 <p:option name="debug-path" select="()"/>
 <p:declare-step type="t:nested"><p:option name="inner"/><p:identity/></p:declare-step>
 <p:identity/>
</p:declare-step>
