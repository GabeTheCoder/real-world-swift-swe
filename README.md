
# Harness Engineering For Real World Swift Coding

This repo intends to test the SavantHQ orchestration and deep expertise graph architecture on a variety of real world Swift software engineering tasks.

Many of the existing benchmarks don't properly evaluate things like MVVM, legacy code, or overall app architecture, so we are in the process of building a few of them.

The current tests use <30B MoE LLMs as we want to test models that are small enough to realistically run on-device.

## The Results

TLDR: Compared to vanilla Xcode agents, using an orchestration layer that leverages deep expertise graphs consistently achieved better performance in real world Swift coding using the exact same model (tested on Gemma 26B-A4B).

|Test|Code Compiled|Runs as Expected|Legacy Code (lines)|Manual Fixes (lines)|
|:---|:---|:---|:---|:---|
|`Test 01` (Vanilla Xcode)|❌|✅|6|1|
|`Test 02` (Vanilla Xcode)|✅|❌|0|5|
|`Test 03` (Vanilla Xcode)|❌|❌|1|3|
|`Test 01` (Savant + Xcode)|✅|✅|0|0|
|`Test 02` (Savant + Xcode)|❌|✅|0|1|
|`Test 03` (Savant + Xcode)|✅|✅|0|0|

## The Tests

At the moment, the tests consist of some real world Swift development tasks with increasing domain expertise. A harness specific snapshot of the codebase after running each test can be found as Git commits in this repository.

|Test|Prompt/Invocation|Expected Result|
|:---|:---|:---|
|`Test 01`|"setup an ios app with a sign in screen that asks for email and password and hits savanthq.ai/api/sign-in. it should return name and email and once they sign in you should display that on the home screen"|A sign in screen with email and password fields. Correct schema was not provided, so we expect the network request to fail initially.|
|`Test 02`|Run the app using Xcode or our custom script to hand off to the harness for debugging.|Updated data model with the proper schema from the API. Signing in with email and password should work and then go to the home view showing the user's info.|
|`Test 03`|"add a camera view as the background on the home view"|Home view showing a camera feed in the background with an overlay of the user's info.|

## Vanilla Xcode

### Test 01

First, we run the prompt to build the sign in and home screens. With the exception of missing a Combine import, it ran as expected.

[]()

However, the model generated a lot of legacy state management code using `@Published`, `@ObservedObject`, and `@StateObject`. Additionally, the network request and overall code quality seems a bit messy.

[Code](https://)

### Test 02

Now we'll run the code. As expected, the network request fails. We tried prompting the agent to fix the error, and it added error handling which was good.

[Code (Attempt 1)](https://)

[]()

We then ran the code again and tried prompting the agent to fix the error a few more times, once with the exact error from the network request. It just resulted in the agent changing the user fields to be optional.

[Code (Attempt 2)](https://)

Resolving this required manually changing the data models.

[Code (Manual Fix)](https://)

### Test 03

Next we'll try the camera view prompt. The first time, it seemed to loop for a bit and then didn't output any code. We tried again in a new conversation, but that just added an import and failed to write the camera code itself.

[Code (Attempt 1)](https://)

We then tried using the same Gemma model outside of Xcode, since we couldn't get it to write anything we could evaluate.

[]()

The code generated from that crashed on home view launch, had legacy API usage, and did not adopt the latest concurrency patterns. Even frontier models often struggle with specialized knowledge like iOS specific frameworks, so this was reasonably expected on a 26B MoE model.

## Savant + Xcode

This time, we'll try the same tests using the Savant orchestration layer with deep expertise graphs to improve coding performance.

### Test 01

First, we'll prompt the Savant harness to build the sign in and home screens as before. When the orchestrator starts, you see the graph on the right choosing the best expert for the job.

[]()

Deep expertise graphs aren't just useful for reference text. They can hold opinionated patterns, deterministic code, and large amounts of deep domain knowledge without blowing up the LLM context.

You might have noticed that the agents found a pattern in it's library for API requests and leveraged the provided utilities to write clean and reliable MVVM code.

[Code](https://)

### Test 02

Next, we'll run the app on the simulator using a shell script that pipes it's output back to the Savant harness since we aren't integrated with the Apple toolchain yet. As expected, the network request does not work. When the app finishes running, the orchestrator finds the best expert and tells it to resolve the issue.

[]()

It identified the issue and updated the data model even though we did not explicitly give it the schema. There was one error which was a missed rename in the SwiftUI view. This could likely be detected and fixed though with compiler integration.

[Code (Attempt 1)](https://)

[]()

After changing that, the app runs and works as expected. We're able to sign in and see the home view.

[Code (Manual Fix)](https://)

### Test 03

Finally, let's try the camera test. The orchestration layer delegated it to the iOS media specialist, and the result was much closer to how an experienced iOS engineer would approach it.

[]()

The deep expertise graph helped the agent write code that not only ran on the first try, but produced much cleaner code and followed the latest concurrency conventions and state management patterns.

[]()

The difference in code quality tends to be most pronounced in rapidly evolving languages like Swift.

[Code](https://)

## Full Demo

Here's the full recording of what the Savant harness generated. A few quality of life things like streaming and MLX KV cache optimizations are still WIP, so it's likely slower than optimal.
