Fill in `<renumber>`, `<number>` (`<renumber>` without a leading `v`), `<major>` (`<renumber>`'s major version) and the step number `<N>`. When `<major>` is the major version `version.json` holds, as in a pre-release project's move to another `0.y.z`, leave out the Change's sentence that starts `When <major> is higher`.

    ### [ ] <N>. Set version.json to <renumber>
    - Files: `version.json` (edit)
    - Change: the release moved to `<renumber>`, and Nerdbank.GitVersioning builds each package's version from `version.json`. Set its `version` value to `"<number>"`. When `<major>` is higher than the major version `version.json` held, as at the first stable release, and its `assemblyVersion` names a `version`, also set `assemblyVersion` to `{ "precision": "major" }`, as The Changelog says. Change nothing else in the file.
    - Done when: `$v = Get-Content -Raw version.json | ConvertFrom-Json; $a = $v.assemblyVersion; if ($v.version -eq '<number>' -and (-not $a -or -not $a.PSObject.Properties['version'] -or "$($a.version)".Split('.')[0] -eq '<major>')) { exit 0 } else { exit 1 }`
