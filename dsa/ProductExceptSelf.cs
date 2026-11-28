


public class Solution
{


    // FIRST SOLUTION USING PREFIX AND POSTFIX ARRAYS WITH 
    // Time Complixity :  O(n)
    // Space Complixity : O(n)

    public int[] ProductExceptSelf(int[] nums)
    {
        int[] prefix = new int[nums.Length];
        prefix[0] = nums[0];
        for (int i = 1; i < nums.Length; i++)
        {

            prefix[i] = prefix[i - 1] * nums[i];

        }


        int[] postfix = new int[nums.Length];
        postfix[nums.Length - 1] = nums[nums.Length - 1];
        for (int i = nums.Length - 2; i >= 0; i--)
        {
            postfix[i] = postfix[i + 1] * nums[i];

        }


        int[] result = new int[nums.Length];

        for (int i = 0; i < nums.Length; i++)
        {

            if (i == 0)
            {
                result[i] = 1 * postfix[i + 1];
            }
            else if (i == nums.Length - 1)
            {
                result[i] = prefix[i - 1] * 1;
            }
            else
            {

                result[i] = prefix[i - 1] * postfix[i + 1];

            }

        }

        return result;

    }



    // Second SOLUTION USING PREFIX AND POSTFIX Variables
    // Time Complixity :  O(n)
    // Space Complixity : O(1)


    public int[] ProductExceptSelf(int[] nums)
    {

        int[] result = new int[nums.Length];

        int prefix = 1;
        for (int i = 0; i < nums.Length; i++)
        {
            result[i] = prefix;
            prefix *= nums[i];
        }


        int postfix = 1;
        for (int i = nums.Length - 1; i >= 0; i--)
        {
            result[i] *= postfix;
            postfix *= nums[i];
        }


        return result;
    }


}




