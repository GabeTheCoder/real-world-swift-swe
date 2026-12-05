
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

<img width="1259" height="713" alt="xcode_1" src="https://github.com/user-attachments/assets/c5eb84a4-a3c0-4c98-87bd-4a0be3f83c03" />

However, the model generated a lot of legacy state management code using `@Published`, `@ObservedObject`, and `@StateObject`. Additionally, the network request and overall code quality seems a bit messy.

[Code](https://github.com/GabeTheCoder/real-world-swift-swe/commit/2e5b7bc63bebe0df51d8a1a7b6b6e544b9e894cb)

### Test 02

Now we'll run the code. As expected, the network request fails. We tried prompting the agent to fix the error, and it added error handling which was good.

[Code (Attempt 1)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/8c97e0f486121331847ac5ef170add48900b0c43)

<img width="1263" height="803" alt="xcode_2" src="https://github.com/user-attachments/assets/de318871-ffd1-4e75-84c0-a952407b5369" />

We then ran the code again and tried prompting the agent to fix the error a few more times, once with the exact error from the network request. It just resulted in the agent changing the user fields to be optional.

[Code (Attempt 2)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/34716179a0956f2dce2115813855ccadf36f70de)

Resolving this required manually changing the data models.

[Code (Manual Fix)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/95bb6783905a051227ff0e34dd44b29897504769)

### Test 03

Next we'll try the camera view prompt. The first time, it seemed to loop for a bit and then didn't output any code. We tried again in a new conversation, but that just added an import and failed to write the camera code itself.

[Code (Attempt 1)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/324685cf928799820fef76293390ddd94f9c43a0)

We then tried using the same Gemma model outside of Xcode, since we couldn't get it to write anything we could evaluate.

<img width="1259" height="742" alt="xcode_3" src="https://github.com/user-attachments/assets/19fbdb99-2646-40c2-9da4-a30bcd249281" />

The code generated from that crashed on home view launch, had legacy API usage, and did not adopt the latest concurrency patterns. Even frontier models often struggle with specialized knowledge like iOS specific frameworks, so this was reasonably expected on a 26B MoE model.

## Savant + Xcode

This time, we'll try the same tests using the Savant orchestration layer with deep expertise graphs to improve coding performance.

### Test 01

First, we'll prompt the Savant harness to build the sign in and home screens as before. When the orchestrator starts, you see the graph on the right choosing the best expert for the job.

https://github.com/user-attachments/assets/c9d34178-5650-42da-a3e7-1084b39d5a42

Deep expertise graphs aren't just useful for reference text. They can hold opinionated patterns, deterministic code, and large amounts of deep domain knowledge without blowing up the LLM context.

You might have noticed that the agents found a pattern in it's library for API requests and leveraged the provided utilities to write clean and reliable MVVM code.

[Code](https://github.com/GabeTheCoder/real-world-swift-swe/commit/7a20e351d3447a64326b015867b7686e2a09f89e)

### Test 02

Next, we'll run the app on the simulator using a shell script that pipes it's output back to the Savant harness since we aren't integrated with the Apple toolchain yet. As expected, the network request does not work. When the app finishes running, the orchestrator finds the best expert and tells it to resolve the issue.

https://github.com/user-attachments/assets/f45b74bc-9197-4680-bb67-b4e5c255256e

It identified the issue and updated the data model even though we did not explicitly give it the schema. There was one error which was a missed rename in the SwiftUI view. This could likely be detected and fixed though with compiler integration.

[Code (Attempt 1)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/c9f1f4581f313de73c9a180526b369a360128bac)

https://github.com/user-attachments/assets/01346636-04c8-4976-ba0d-6b649026c9e8

After changing that, the app runs and works as expected. We're able to sign in and see the home view.

[Code (Manual Fix)](https://github.com/GabeTheCoder/real-world-swift-swe/commit/172160a5c5af77f922b91eb10bdecbd06f1fc215)

### Test 03

Finally, let's try the camera test. The orchestration layer delegated it to the iOS media specialist, and the result was much closer to how an experienced iOS engineer would approach it.

https://github.com/user-attachments/assets/550819e2-3091-42d1-8e45-9bc97243e2f8

The deep expertise graph helped the agent write code that not only ran on the first try, but produced much cleaner code and followed the latest concurrency conventions and state management patterns.

<img width="1440" height="745" alt="Screenshot 2026-12-05 at 7 41 11 AM" src="https://github.com/user-attachments/assets/5bb13b6b-c52f-486c-8c8f-e5ae1c581911" />

The difference in code quality tends to be most pronounced in rapidly evolving languages like Swift.

[Code](https://github.com/GabeTheCoder/real-world-swift-swe/commit/784e9cede7f80a4030cc7e4d9c454650dc324604)

## Full Demo

Here's the full recording of what the Savant harness generated. A few quality of life things like streaming and MLX KV cache optimizations are still WIP, so it's likely slower than optimal.

[Demo](https://github.com/GabeTheCoder/real-world-swift-swe/blob/main/savant_full.mp4)
