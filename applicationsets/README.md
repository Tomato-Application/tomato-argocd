# ApplicationSets

Use ApplicationSets to generate Argo CD Applications from approved service/environment definitions. Start with dev only. Define explicit generators, templates, labels, destination namespaces and project restrictions. Avoid broad generators that unintentionally deploy every repository directory or grant cluster-wide privileges.

Before enabling an ApplicationSet, test its generated Application set, deletion behavior, sync policy and production isolation. Document how to preview, pause and roll back generated Applications.
