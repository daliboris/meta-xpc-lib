# meta-xpc-lib

XProc 3.0 library for metaprogramming: it reads XProc pipelines and generates or rearranges their code.

| File | Purpose |
|---|---|
| `src/xproc/meta-xpc-lib.xpl` | step `xmeta:generate-chains`: generates a library whose steps run chains of stylesheets in one transformation, or checks that a stored one is up to date |
| `src/xslt/transform-chains-generate.xsl` | the generator used by the step |
| `src/xslt/transform-chain.xsl` | runs a sequence of stylesheets in one transformation; the generated steps use it |
| `src/xslt/xproc-options.xsl` | functions `xmeta:options`, `xmeta:option-values`, `xmeta:string-literals`: read `p:option` declarations |

Namespace `xmeta`: `https://www.daliboris.cz/ns/xproc/meta/1.0`.

## Chains of stylesheets

A step of the source library has a branch for debugging with single `p:xslt` steps, and a fast one that calls the generated step:

```xml
<p:choose>
 <p:when test="$debug">
  <p:xslt>…</p:xslt>
  <xlog:store … />
  <p:xslt>…</p:xslt>
 </p:when>
 <p:otherwise><my:step-chain /></p:otherwise>
</p:choose>
```

Calls of other steps of the same library are replaced by the stylesheets of these steps. What a chain cannot express (other steps, variables in the parameters) is an error.

## Tests

`xspec.bat -e src\tests\xspec\<name>.xspec`

## License

GNU General Public License, version 3; see `LICENSE`.
