Numba Maintenance
=================

About
-----

Documenting Numba maintenance, seeks to answer the question how do I become a
maintainer? Where the loose definition of maintainer is (amongst other things):
authority to approve pull-requests for merge on the main project repositories.

This document was written in order to capture the processes that have been
established over the lifetime of the project. As such it is a combination of
aspects that have emerged and ones that have been designed. The processes
themselves can be modified, but no meta-process for modification exists.

The document has been written to provide prospective maintainers with a
perspective and an idea of the process to obtain maintainer status.

Last updated: check the git log for this file.

General Principles
------------------

There are three levels of maintainer within the Numba project:

* fpoc-maintainer -- can triage a limited number of repos.
* full-maintainer -- can merge PRs for larger subset of repos.
* owner           -- full access to entire org, ability to add/remove users
                     create repos and full access to all repos.

The groups mentioned above map directly to the following three GitHub "teams":

* https://github.com/orgs/numba/teams/numba-fpoc
* https://github.com/orgs/numba/teams/numba-org-maintain
* https://github.com/orgs/numba/teams/numba-org-own

(The above links will only work, once you are a member of the GitHub org.)

There is a weekly maintainer meeting on Tuesdays at approximately 15:00 UTC.
(It may "wobble" occasionally -- depending on different regions changing to
daylight savings time).

All maintainers are expected to participate in the weekly maintainer meeting.

All maintainers are expected to participate in the FPOC-rotation. This means
you are the "first port of call" -- the first responder to incoming issues and
pull-requests. The current maintainer on FPOC-rotation is also responsible for
chairing the weekly meeting and presenting all new issues and pull-requests so
they can be discussed.

The main communication chat for maintainers is not public.

There is also a public meeting on Tuesdays at approximately 16:30 UTC.

How Do I become a Maintainer?
-----------------------------

Becoming a full maintainer may be possible if you follow the following
suggestions:

* Contribute to Numba or one of its subprojects  in a meaningful way for some
  time.
* Establish contact with a current maintainer and present your case.
* The current maintainer will propose for you to join during the weekly
  maintainer meeting. They vouch for you.
* Any full maintainer present during the meeting may veto the proposal.
* If there is no veto you are accepted into the fpoc-group, this will give you
  group access and limited triage rights.
* You will be expected to participate in the FPOC rota and to show up to
  weekly triage meetings as mentioned above.
* You may request to be upgraded to full maintainer at regular intervals. This
  will give you the ability to approve PRs across all important repos in the org.
* Again, this is down to a proposal during the weekly maintainer meeting and
  any full maintainer can veto.
* No process exists for becoming owner. This permission is granted to suitable
  individuals on an ad-hoc basis, decided on by current owners.

Note that, the above is only a suggestion. It may work, it may not, there are
no guarantees. You may assume the basic principle that such a decision is based
on is general consensus within the current group of maintainers.